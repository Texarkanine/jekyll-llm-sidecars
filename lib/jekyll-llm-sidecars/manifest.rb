# frozen_string_literal: true

module JekyllLlmSidecars
  # One row per output path. A second insert for a path fails.
  class Manifest
    class Collision < StandardError; end

    Row = Data.define(:path, :kind, :entries, :scope)

    # @param configuration [Configuration]
    # @param scopes [Array<Scope>]
    # @param entries [Array<Entry>]
    # @return [Array<Row>]
    def self.build(configuration, scopes, entries)
      manifest = new
      manifest.add_llms_txt(configuration, scopes)
      manifest.add_llms_full_txt(configuration, scopes)
      manifest.add_sidecars(configuration, entries)
      manifest.rows
    end

    def initialize
      @rows = {}
    end

    # @param path [String]
    # @param kind [Symbol]
    # @param entries [Array<Entry>]
    # @param scope [Scope, nil]
    # @return [Row]
    def add(path, kind, entries, scope = nil)
      raise Collision, "duplicate output path #{path}" if @rows.key?(path)

      @rows[path] = Row.new(path: path, kind: kind, entries: entries, scope: scope)
    end

    # @return [Array<Row>]
    def rows
      @rows.values
    end

    # @param configuration [Configuration]
    # @param scopes [Array<Scope>]
    # @return [void]
    def add_llms_txt(configuration, scopes)
      return unless configuration.create_llms_txt?

      scopes.each do |scope|
        add(output_path(scope.path_prefix, "llms.txt"), :llms_txt, scope.entries, scope)
      end
    end

    # @param configuration [Configuration]
    # @param scopes [Array<Scope>]
    # @return [void]
    def add_llms_full_txt(configuration, scopes)
      return unless configuration.create_llms_full_txt?

      scopes.each do |scope|
        markdown_entries = scope.entries.select { |entry| markdown?(entry.page) }
        add(output_path(scope.path_prefix, "llms-full.txt"), :llms_full_txt, markdown_entries, scope)
      end
    end

    # @param configuration [Configuration]
    # @param entries [Array<Entry>]
    # @return [void]
    def add_sidecars(configuration, entries)
      return unless configuration.create_sidecars?

      entries.each do |entry|
        next unless markdown?(entry.page)

        add(sidecar_path(entry.page.url), :sidecar, [entry])
      end
    end

    private

    # /x/foo.html is the archive page itself, so its scope files go in /x/foo/.
    def output_path(prefix, filename)
      prefix = prefix.delete_suffix(".html")
      prefix = "#{prefix}/" unless prefix.end_with?("/")

      "#{prefix}#{filename}"
    end

    def sidecar_path(url)
      return "#{url}index.md" if url.end_with?("/")

      leaf = url.rpartition("/").last
      return "#{url}.md" unless leaf.include?(".")

      url.sub(/\.[^.]+\z/, ".md")
    end

    def markdown?(page)
      extension = page.extname.delete_prefix(".")
      markdown_extensions(page).include?(extension)
    end

    def markdown_extensions(page)
      page.site.config.fetch("markdown_ext").split(",").map(&:strip)
    end
  end
end
