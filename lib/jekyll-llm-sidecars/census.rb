# frozen_string_literal: true

module JekyllLlmSidecars
  # Selects documents and registers one Entry for each of them.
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
      documents.filter_map do |item|
        next unless item.write?
        next if opted_out?(item)
        next if excluded?(item)

        Entry.new(
          item: item,
          summary_computer: ->(document) { Summary.line(document) },
          body_computer: ->(document) { Body.call(document) },
          preamble_computer: ->(entry) { Preamble.call(entry) }
        )
      end
    end

    private

    def documents
      @configuration.include.flat_map { |name| documents_named(name) }
    end

    def documents_named(name)
      return @site.pages if name == "pages"

      @site.collections[name]&.docs || []
    end

    def warn_unknown_labels
      @configuration.include.each do |name|
        next if name == "pages" || @site.collections.key?(name)

        Jekyll.logger.warn(
          "Jekyll LLM Sidecars:",
          "Unknown include_paths label #{name.inspect}; no such collection, it will be ignored"
        )
      end
    end

    def warn_unwritable_collections
      @configuration.include.each do |name|
        collection = @site.collections[name]
        next unless collection
        next if collection.write?

        Jekyll.logger.warn(
          "Jekyll LLM Sidecars:",
          "Skipping collection #{collection.label} because Jekyll does not write it"
        )
      end
    end

    def opted_out?(item)
      item.data["llms"] == false
    end

    def excluded?(item)
      @configuration.exclude.any? do |glob|
        candidate_paths(item).any? do |path|
          File.fnmatch?(glob, path, File::FNM_PATHNAME)
        end
      end
    end

    def candidate_paths(item)
      [item.url, "/#{item.relative_path}", item.path]
    end
  end
end
