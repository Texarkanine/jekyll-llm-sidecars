# frozen_string_literal: true

module JekyllLlmSidecars
  # One page or document. Summary, preamble, and body are slots filled on first read.
  class Entry
    UNSET = Object.new

    # Returns the Entry already registered for this page. The first call
    # stores the object and its computers. A later call for the same page
    # returns that object.
    #
    # @param page [Jekyll::Page, Jekyll::Document]
    # @param summary_computer [#call] called with page
    # @param body_computer [#call] called with page
    # @param preamble_computer [#call] called with this Entry
    # @return [Entry]
    def self.new(page:, summary_computer:, body_computer:, preamble_computer:)
      registry[page] ||= super
    end

    # Drops every registration. The census calls this at the start of a build.
    #
    # @return [void]
    def self.reset!
      @registry = nil
    end

    def self.registry
      @registry ||= {}.compare_by_identity
    end
    private_class_method :registry

    # @param page [Jekyll::Page, Jekyll::Document]
    # @param summary_computer [#call] called with page
    # @param body_computer [#call] called with page
    # @param preamble_computer [#call] called with this Entry
    def initialize(page:, summary_computer:, body_computer:, preamble_computer:)
      @page = page
      @summary_computer = summary_computer
      @body_computer = body_computer
      @preamble_computer = preamble_computer
      @summary = UNSET
      @body = UNSET
      @preamble = UNSET
    end

    # @return [Jekyll::Page, Jekyll::Document]
    attr_reader :page

    # @return [Object] the summary slot, filled on first read
    def summary
      return @summary unless @summary.equal?(UNSET)

      @summary = @summary_computer.call(@page)
    end

    # @return [Object] the body slot, filled on first read
    def body
      return @body unless @body.equal?(UNSET)

      @body = @body_computer.call(@page)
    end

    # @return [Object] the preamble slot, filled on first read
    def preamble
      return @preamble unless @preamble.equal?(UNSET)

      @preamble = @preamble_computer.call(self)
    end
  end
end
