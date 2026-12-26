# frozen_string_literal: true

module JekyllLlmSidecars
  # Reads the `llm_sidecars` config block. A missing block uses the README defaults.
  # A key that is present wins, including an explicit false or an empty list.
  class Configuration
    DEFAULT_INCLUDE = %w[pages posts].freeze
    DEFAULT_EXCLUDE = ["/README.md", "/CHANGELOG.md", "/404.html", "/assets/**/*"].freeze
    KNOWN_KEYS = %w[
      create_markdown create_llms_txt create_llms_full include_categories
      include_collections include_paths exclude_paths
    ].freeze

    # @param site [Jekyll::Site]
    def initialize(site)
      block = site.config["llm_sidecars"]
      @block = block.is_a?(Hash) ? block : {}
      warn_non_mapping(block)
      warn_unknown_keys
    end

    # @return [Boolean]
    def markdown
      flag("create_markdown", true)
    end

    # @return [Boolean]
    def llms_txt
      flag("create_llms_txt", true)
    end

    # @return [Boolean]
    def llms_full
      flag("create_llms_full", false)
    end

    # @return [Boolean]
    def categories
      flag("include_categories", false)
    end

    # @return [Boolean]
    def collections
      flag("include_collections", false)
    end

    # @return [Array<String>]
    def include
      list("include_paths", DEFAULT_INCLUDE).uniq
    end

    # @return [Array<String>]
    def exclude
      list("exclude_paths", DEFAULT_EXCLUDE)
    end

    private

    def warn_non_mapping(block)
      return if block.nil? || block.is_a?(Hash)

      Jekyll.logger.warn(
        "Jekyll LLM Sidecars:",
        "llm_sidecars should be a mapping of options, got #{block.class}; ignoring it"
      )
    end

    def warn_unknown_keys
      @block.each_key do |key|
        next if KNOWN_KEYS.include?(key)

        Jekyll.logger.warn(
          "Jekyll LLM Sidecars:",
          "Unknown llm_sidecars option #{key.inspect}; it will be ignored"
        )
      end
    end

    def flag(key, default)
      @block.fetch(key, default)
    end

    def list(key, default)
      if @block.key?(key)
        Array(@block.fetch(key))
      else
        default
      end
    end
  end
end
