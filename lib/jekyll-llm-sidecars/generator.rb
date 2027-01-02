# frozen_string_literal: true

require "pathname"

module JekyllLlmSidecars
  class << self
    attr_accessor :build_state
  end

  # Href targets and destination files for one site build.
  class BuildState
    def initialize(hrefs:, files:)
      @hrefs = hrefs
      @files = files
    end

    attr_reader :files

    def href_for(page)
      @hrefs[page]
    end
  end

  # Binds census entries to manifest rows and enqueues those files.
  class Generator < Jekyll::Generator
    priority :lowest
    # @param site [Jekyll::Site]
    # @return [void]
    def generate(site)
      configuration = Configuration.new(site)
      entries = Census.call(site, configuration)
      scopes = ScopeBuilder.call(site, configuration, entries)
      rows = writable_rows(site, Manifest.build(configuration, scopes, entries))
      sidecar_rows = rows.select { |row| row.kind == :sidecar }
      sidecar_paths = sidecar_rows.to_h { |row| [row.entries.first, row.path] }
      hrefs = sidecar_rows.to_h { |row| [row.entries.first.page, absolute(site, row.path)] }
      files = rows.to_h do |row|
        [destination_path(site, row.path), render_row(row, site, sidecar_paths)]
      end
      JekyllLlmSidecars.build_state = BuildState.new(hrefs: hrefs, files: files)
    end

    private

    # Warns about and drops each row that one of Jekyll's own files leaves no room for.
    def writable_rows(site, rows)
      occupied = site_destinations(site)
      rows.reject do |row|
        message = skip_message(site, row, occupied)
        Jekyll.logger.warn("Jekyll LLM Sidecars:", message) if message
        message
      end
    end

    def skip_message(site, row, occupied)
      destination = destination_path(site, row.path)
      file = Pathname(destination).dirname.ascend.map(&:to_s).find { |path| occupied.include?(path) }
      if row.kind == :sidecar && occupied.include?(destination)
        "Skipping sidecar #{row.path} because that file already exists"
      elsif file
        "Skipping #{row.path} because #{file.delete_prefix(site.dest)} is a file"
      end
    end

    def render_row(row, site, sidecar_paths)
      case row.kind
      when :llms_txt
        llms_txt_text(row.scope, site, sidecar_paths)
      when :llms_full_txt
        llms_full_txt_text(row, site)
      when :sidecar
        entry = row.entries.first
        "#{entry.preamble}#{entry.body}"
      end
    end

    def scope_header_blocks(scope)
      blocks = [scope.title.empty? ? "#" : "# #{scope.title}"]
      blocks << "> #{scope.description}" if scope.description
      blocks
    end

    def llms_full_txt_text(row, site)
      blocks = scope_header_blocks(row.scope) +
               ordered_entries(row.entries).map { |entry| llms_full_txt_block(entry, site) }
      "#{blocks.join("\n\n")}\n"
    end

    def llms_full_txt_block(entry, site)
      header = "#{entry.preamble}Source: #{absolute(site, entry.page.url)}"
      body = entry.body.sub(/\n+\z/, "")
      return header if body.empty?

      "#{header}\n\n#{body}"
    end

    def llms_txt_text(scope, site, sidecar_paths)
      blocks = scope_header_blocks(scope)
      llms_txt_sections(scope).each do |heading, section_entries|
        items = section_entries.map do |entry|
          path = sidecar_paths.fetch(entry, entry.page.url)
          llms_txt_item(entry, path, site)
        end
        blocks << "## #{heading}\n\n#{items.join("\n")}"
      end
      "#{blocks.join("\n\n")}\n"
    end

    def llms_txt_item(entry, path, site)
      line = entry.summary
      text = "- [#{line.title}](#{absolute(site, path)})"
      line.notes.nil? ? text : "#{text}: #{line.notes}"
    end

    def llms_txt_sections(scope)
      ordered_groups(scope.entries).map { |label, grouped| [heading_for(label), grouped] }
    end

    def ordered_entries(entries)
      ordered_groups(entries).flat_map { |_label, grouped| grouped }
    end

    def ordered_groups(entries)
      groups = entries.group_by { |entry| section_label(entry.page) }
      head = %w[posts pages].filter_map do |label|
        grouped = groups.delete(label)
        [label, grouped] if grouped
      end
      head + groups.sort
    end

    def section_label(page)
      return "pages" if page.is_a?(Jekyll::Page)

      page.collection.label
    end

    def heading_for(label)
      label.sub(/\A./, &:upcase)
    end

    def site_destinations(site)
      destinations = Set.new
      # Jekyll 4 Site#in_dest_dir ignores destination's dest argument and always prefixes Site#dest.
      site.each_site_file { |page| destinations << page.destination(site.dest) }
      destinations
    end

    def destination_path(site, path)
      Jekyll.sanitized_path(site.dest, Jekyll::URL.unescape_path(path))
    end

    # Returns the same public URL Jekyll's absolute_url filter emits for the
    # escaped path. href_path runs first so '?' and '#' stay path characters.
    def absolute(site, path)
      UrlFilterHost.new(site).absolute_url(href_path(path))
    end

    # Percent-encodes a public href path without decoding reserved sequences
    # such as %3F. Raw spaces and non-ASCII characters are still escaped.
    def href_path(path)
      path.gsub(/%[0-9A-Fa-f]{2}|./) do |token|
        if token.length == 3
          token
        elsif token.match?(%r{\A[A-Za-z0-9\-._~!$&'()*+,;=:@/]\z})
          token
        else
          token.bytes.map { |byte| format("%%%02X", byte) }.join
        end
      end
    end
  end

  # Hosts Jekyll's URL filters so plugin links follow the same baseurl rules.
  class UrlFilterHost
    include Jekyll::Filters

    def initialize(site)
      @context = Liquid::Context.new
      @context.registers[:site] = site
    end
  end
end
