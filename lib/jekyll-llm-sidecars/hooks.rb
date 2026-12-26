# frozen_string_literal: true

require "fileutils"

module JekyllLlmSidecars
  # Writes this plugin's destination files and inserts Markdown alternate links.
  module Hooks
    # @param site [Jekyll::Site]
    # @return [void]
    def self.inject(site)
      state = JekyllLlmSidecars.build_state
      return unless state

      documents(site).each do |document|
        href = state.href_for(document)
        next if href.nil?
        next if document.output.nil?

        tag = %(<link rel="alternate" type="text/markdown" href="#{href}">)
        document.output = document.output.sub("</head>", "#{tag}</head>")
      end
    end

    # @param obsolete [Array<String>] absolute destination paths the cleaner will delete
    # @return [void]
    def self.keep_destinations(obsolete)
      state = JekyllLlmSidecars.build_state
      return if state.nil?

      obsolete.delete_if { |path| state.files.key?(path) }
    end

    # @param site [Jekyll::Site]
    # @return [void]
    def self.write(_site)
      state = JekyllLlmSidecars.build_state
      return unless state

      state.files.each do |dest_path, content|
        FileUtils.mkdir_p(File.dirname(dest_path))
        File.write(dest_path, content, mode: "wb")
      end
    end

    def self.documents(site)
      site.pages + site.documents
    end
    private_class_method :documents
  end
end

Jekyll::Hooks.register(:site, :after_reset) do |_site|
  JekyllLlmSidecars.build_state = nil
end

Jekyll::Hooks.register(:site, :post_render) do |site|
  JekyllLlmSidecars::Hooks.inject(site)
end

Jekyll::Hooks.register(:clean, :on_obsolete) do |obsolete|
  JekyllLlmSidecars::Hooks.keep_destinations(obsolete)
end

Jekyll::Hooks.register(:site, :post_write) do |site|
  JekyllLlmSidecars::Hooks.write(site)
end
