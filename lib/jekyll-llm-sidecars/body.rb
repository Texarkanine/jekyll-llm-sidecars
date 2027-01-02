# frozen_string_literal: true

module JekyllLlmSidecars
  # Renders a page's source body once. Liquid runs. Converters and layouts do not.
  class Body
    # @param page [Jekyll::Page, Jekyll::Document]
    # @return [String] front matter is already absent from page.content
    def self.call(page)
      render(page, page.content)
    end

    # Renders a caller-supplied string with the same Liquid payload, registers,
    # and strict flags that .call uses for the page body.
    #
    # @param page [Jekyll::Page, Jekyll::Document]
    # @param content [String]
    # @return [String]
    def self.render(page, content)
      return content unless page.render_with_liquid?

      render_liquid(page, content)
    end

    def self.render_liquid(page, content)
      payload = page.site.site_payload
      liquid_page = page.to_liquid
      payload["page"] = liquid_page
      liquid = page.site.config.fetch("liquid")
      info = {
        registers: { site: page.site, page: liquid_page },
        strict_filters: liquid["strict_filters"],
        strict_variables: liquid["strict_variables"]
      }
      Liquid::Template.parse(content, line_numbers: true).render!(payload, info)
    end
    private_class_method :render_liquid
  end
end
