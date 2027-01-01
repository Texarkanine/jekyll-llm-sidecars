# frozen_string_literal: true

module JekyllLlmSidecars
  # Builds the llms.txt title and notes from fields Jekyll already stored.
  class Summary
    Line = Data.define(:title, :notes)

    # A blank excerpt is skipped without rendering its Liquid.
    #
    # @param page [Jekyll::Page, Jekyll::Document]
    # @return [Line] link title and optional notes; notes are one line
    def self.line(page)
      Line.new(title(page), notes(page))
    end

    def self.title(page)
      stored = present_string(page.data["title"])
      return stored if stored

      filename(page)
    end
    private_class_method :title

    def self.filename(page)
      if page.respond_to?(:name)
        named = present_string(page.name)
        return named if named
      end

      page.basename
    end
    private_class_method :filename

    def self.notes(page)
      text = present_string(page.data["description"]) || excerpt_text(page)
      return if text.nil?

      present_string(text.gsub(/\r\n|\n|\r/, " ").strip)
    end
    private_class_method :notes

    def self.excerpt_text(page)
      excerpt = page.data["excerpt"]
      raw = if excerpt.is_a?(String)
              excerpt
            elsif excerpt.respond_to?(:content)
              excerpt.content
            end
      source = present_string(raw)
      return if source.nil?

      Body.render(page, source)
    end
    private_class_method :excerpt_text

    def self.present_string(value)
      return unless value.is_a?(String)
      return unless value.match?(/\S/)

      value
    end
    private_class_method :present_string
  end
end
