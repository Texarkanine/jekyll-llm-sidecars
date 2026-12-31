# frozen_string_literal: true

module JekyllLlmSidecars
  # Reads the `llm_sidecars` config block. A missing block uses the README defaults.
  # A key that is present with a valid value kind wins, including an explicit false or an empty list.
  class Configuration
    DEFAULT_INCLUDED_COLLECTIONS = %w[posts].freeze
    DEFAULT_EXCLUDED_GLOBS = ["/README.md", "/CHANGELOG.md", "/404.html", "/assets/**/*"].freeze
    BOOLEAN_KEYS = %w[
      create_sidecars create_llms_txt create_llms_full_txt
      create_category_scopes create_collection_scopes include_pages
    ].freeze
    LIST_KEYS = %w[included_collections excluded_globs].freeze
    KNOWN_KEYS = (BOOLEAN_KEYS + LIST_KEYS).freeze
    RENAMED_KEYS = {
      "create_markdown" => "create_sidecars",
      "create_llms_full" => "create_llms_full_txt",
      "include_categories" => "create_category_scopes",
      "include_collections" => "create_collection_scopes",
      "include_paths" => "include_pages and included_collections",
      "exclude_paths" => "excluded_globs"
    }.freeze

    # @param site [Jekyll::Site]
    def initialize(site)
      block = site.config["llm_sidecars"]
      @block = block.is_a?(Hash) ? block : {}
      warn_non_mapping(block)
      warn_keys
      warn_invalid_values
    end

    # @return [Boolean]
    def create_sidecars?
      flag("create_sidecars", true)
    end

    # @return [Boolean]
    def create_llms_txt?
      flag("create_llms_txt", true)
    end

    # @return [Boolean]
    def create_llms_full_txt?
      flag("create_llms_full_txt", false)
    end

    # @return [Boolean]
    def create_category_scopes?
      flag("create_category_scopes", false)
    end

    # @return [Boolean]
    def create_collection_scopes?
      flag("create_collection_scopes", false)
    end

    # @return [Boolean]
    def include_pages?
      flag("include_pages", true)
    end

    # @return [Array<String>]
    def included_collections
      list("included_collections", DEFAULT_INCLUDED_COLLECTIONS).uniq
    end

    # @return [Array<String>]
    def excluded_globs
      list("excluded_globs", DEFAULT_EXCLUDED_GLOBS)
    end

    private

    def warn_non_mapping(block)
      return if block.nil? || block.is_a?(Hash)

      Jekyll.logger.warn(
        "Jekyll LLM Sidecars:",
        "llm_sidecars should be a mapping of options, got #{block.class}; ignoring it"
      )
    end

    def warn_keys
      @block.each_key do |key|
        next if KNOWN_KEYS.include?(key)

        replacement = RENAMED_KEYS[key]
        if replacement
          Jekyll.logger.warn(
            "Jekyll LLM Sidecars:",
            "Option #{key.inspect} was removed; use #{replacement} instead"
          )
        else
          Jekyll.logger.warn(
            "Jekyll LLM Sidecars:",
            "Unknown llm_sidecars option #{key.inspect}; it will be ignored"
          )
        end
      end
    end

    def warn_invalid_values
      @block.each do |key, value|
        if BOOLEAN_KEYS.include?(key)
          warn_invalid_value(key, "boolean", value) unless boolean?(value)
        elsif LIST_KEYS.include?(key)
          warn_invalid_value(key, "list", value) unless value.is_a?(Array)
        end
      end
    end

    def warn_invalid_value(key, expected, value)
      Jekyll.logger.warn(
        "Jekyll LLM Sidecars:",
        "Option #{key.inspect} should be a #{expected}, got #{value.class}; using default"
      )
    end

    def boolean?(value)
      value.instance_of?(TrueClass) || value.instance_of?(FalseClass)
    end

    def flag(key, default)
      value = @block[key]
      boolean?(value) ? value : default
    end

    def list(key, default)
      value = @block[key]
      value.is_a?(Array) ? value : default
    end
  end
end
