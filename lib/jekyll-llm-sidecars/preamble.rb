# frozen_string_literal: true

module JekyllLlmSidecars
  # Heading block shared by a Markdown sidecar and its llms-full.txt block. The H1 is
  # the title from entry.summary. A post also gets a date line, and the author when
  # that value is a non-blank string. The string ends with a blank line so it can be
  # concatenated directly.
  class Preamble
    # @param entry [Entry]
    # @return [String]
    def self.call(entry)
      heading = "# #{entry.summary.title}\n\n"
      meta = meta_line(entry.page)
      meta ? "#{heading}#{meta}\n\n" : heading
    end

    def self.meta_line(page)
      return unless post?(page)

      date = page.data["date"].strftime("%Y-%m-%d")
      author = author_text(page.data["author"])
      author ? "#{date} - #{author}" : date
    end
    private_class_method :meta_line

    def self.post?(page)
      page.respond_to?(:collection) && page.collection&.label == "posts"
    end
    private_class_method :post?

    def self.author_text(value)
      return unless value.is_a?(String)
      return unless value.match?(/\S/)

      value
    end
    private_class_method :author_text
  end
end
