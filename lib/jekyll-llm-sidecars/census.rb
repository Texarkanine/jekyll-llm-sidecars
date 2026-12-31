# frozen_string_literal: true

module JekyllLlmSidecars
  # Selects pages and collection documents and registers one Entry for each of them.
  class Census
    # @param site [Jekyll::Site]
    # @param configuration [Configuration]
    # @return [Array<Entry>]
    def self.call(site, configuration)
      Entry.reset!
      new(site, configuration).entries
    end

    def initialize(site, configuration)
      @site = site
      @configuration = configuration
    end

    def entries
      warn_unknown_labels
      warn_unwritable_collections
      documents.filter_map do |page|
        next unless page.write?

        warn_removed_front_matter(page)
        next if opted_out?(page)
        next if excluded?(page)

        Entry.new(
          page: page,
          summary_computer: ->(document) { Summary.line(document) },
          body_computer: ->(document) { Body.call(document) },
          preamble_computer: ->(entry) { Preamble.call(entry) }
        )
      end
    end

    private

    def documents
      pages = @configuration.include_pages? ? @site.pages : []
      pages + @configuration.included_collections.flat_map { |name| @site.collections[name]&.docs || [] }
    end

    def warn_unknown_labels
      @configuration.included_collections.each do |name|
        next if @site.collections.key?(name)

        Jekyll.logger.warn(
          "Jekyll LLM Sidecars:",
          "Unknown included_collections label #{name.inspect}; no such collection, it will be ignored"
        )
      end
    end

    def warn_unwritable_collections
      @configuration.included_collections.each do |name|
        collection = @site.collections[name]
        next unless collection
        next if collection.write?

        Jekyll.logger.warn(
          "Jekyll LLM Sidecars:",
          "Skipping collection #{collection.label} because Jekyll does not write it"
        )
      end
    end

    def warn_removed_front_matter(page)
      return unless page.data.key?("llms") || !page.data["llms"].nil?

      Jekyll.logger.warn(
        "Jekyll LLM Sidecars:",
        "Front matter \"llms\" in #{page.relative_path} was removed; use create_llm_sidecars instead"
      )
    end

    def opted_out?(page)
      value = page.data["create_llm_sidecars"]
      return false unless page.data.key?("create_llm_sidecars") || !value.nil?
      return !value if value.instance_of?(TrueClass) || value.instance_of?(FalseClass)

      Jekyll.logger.warn(
        "Jekyll LLM Sidecars:",
        "Front matter \"create_llm_sidecars\" in #{page.relative_path} should be a boolean, " \
        "got #{value.class}; ignoring it"
      )
      false
    end

    def excluded?(page)
      @configuration.excluded_globs.any? do |glob|
        candidate_paths(page).any? do |path|
          File.fnmatch?(glob, path, File::FNM_PATHNAME)
        end
      end
    end

    def candidate_paths(page)
      [page.url, "/#{page.relative_path}", page.path]
    end
  end
end
