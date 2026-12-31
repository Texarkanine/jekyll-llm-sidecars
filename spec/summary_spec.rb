# frozen_string_literal: true

require "spec_helper"

RSpec.describe JekyllLlmSidecars::Summary do
  describe ".line" do
    def line_for(item)
      described_class.line(item)
    end

    def page_double(data:, name: "my-page.md")
      instance_double(Jekyll::Page, data: data, name: name)
    end

    def document_double(data:, basename:)
      instance_double(Jekyll::Document, data: data, basename: basename)
    end

    def item_from(files, config = {}, name:)
      site = build_site(files, config)
      (site.pages + site.documents).find { |doc| doc.relative_path.end_with?(name) }
    end

    it "uses a non-blank stored title as the link text" do
      item = page_double(data: { "title" => "Stored" })

      expect(line_for(item).title).to eq("Stored")
    end

    it "keeps a ] in the title" do
      item = page_double(data: { "title" => "see ] this" })

      expect(line_for(item).title).to eq("see ] this")
    end

    it "uses the page filename, extension included, when the title is missing" do
      item = page_double(data: {})

      expect(line_for(item).title).to eq("my-page.md")
    end

    it "uses the page filename when the title is not a string" do
      item = page_double(data: { "title" => 1 })

      expect(line_for(item).title).to eq("my-page.md")
    end

    it "uses the basename when the page name is blank" do
      item = instance_double(Jekyll::Page, data: {}, name: "   ", basename: "file.md")

      expect(line_for(item).title).to eq("file.md")
    end

    it "uses a string-subclass excerpt as notes" do
      item = item_from({ "_posts/2020-01-03-alpha.md" => "---\n---\nIgnored.\n" }, name: "alpha.md")
      item.data["excerpt"] = Class.new(String).new("subclass excerpt")

      expect(line_for(item).notes).to eq("subclass excerpt")
    end

    it "uses the page filename when the title is blank" do
      item = page_double(data: { "title" => "  " })

      expect(line_for(item).title).to eq("my-page.md")
    end

    it "uses the document basename when a document title is blank" do
      item = document_double(data: { "title" => "" }, basename: "hello-world.md")

      expect(line_for(item).title).to eq("hello-world.md")
    end

    it "uses a non-blank description as the notes" do
      item = page_double(data: { "title" => "T", "description" => "A description" })

      expect(line_for(item).notes).to eq("A description")
    end

    it "prefers description over an excerpt" do
      excerpt = instance_double(Jekyll::Excerpt, content: "From the body")
      item = page_double(data: { "description" => "From the front matter", "excerpt" => excerpt })

      expect(line_for(item).notes).to eq("From the front matter")
    end

    it "uses an excerpt string when description is absent" do
      item = item_from({ "_posts/2020-01-03-alpha.md" => "---\n---\nIgnored.\n" }, name: "alpha.md")
      item.data["excerpt"] = "First paragraph"

      expect(line_for(item).notes).to eq("First paragraph")
    end

    it "omits notes when the excerpt is not text" do
      item = page_double(data: { "excerpt" => 1 })

      expect(line_for(item).notes).to be_nil
    end

    it "uses Excerpt#content when description is absent" do
      item = item_from(
        { "_posts/2020-01-03-alpha.md" => "---\n---\nFirst paragraph\n" },
        name: "alpha.md"
      )

      expect(line_for(item).notes).to eq("First paragraph")
    end

    it "omits notes when description and excerpt are absent" do
      item = page_double(data: {})

      expect(line_for(item).notes).to be_nil
    end

    it "omits notes when description and excerpt are blank" do
      item = item_from({ "_posts/2020-01-03-alpha.md" => "---\n---\nIgnored.\n" }, name: "alpha.md")
      item.data["description"] = ""
      item.data["excerpt"] = " \n "

      expect(line_for(item).notes).to be_nil
    end

    it "turns newlines in notes into spaces" do
      item = page_double(data: { "description" => "one\rtwo\r\nthree\n\nfour" })

      expect(line_for(item).notes).to eq("one two three  four")
    end

    it "falls through a blank description to the excerpt and still collapses newlines" do
      item = item_from({ "_posts/2020-01-03-alpha.md" => "---\n---\nIgnored.\n" }, name: "alpha.md")
      item.data["description"] = "  "
      item.data["excerpt"] = "line\nbreak"

      expect(line_for(item).notes).to eq("line break")
    end

    # A post with no description and Liquid in the first paragraph uses the
    # rendered excerpt as notes, not the Liquid source.
    it "renders excerpt Liquid in notes" do
      item = item_from(
        { "_posts/2024-06-01-second.md" => "---\n---\nSecond post on {{ site.title }}.\n" },
        { "title" => "The Blog" },
        name: "second.md"
      )

      expect(line_for(item).notes).to eq("Second post on The Blog.")
    end

    # Excerpt tags such as post_url or link render to URL text in the note.
    it "renders excerpt Liquid tags in notes" do
      item = item_from(
        {
          "_posts/2020-01-02-target.md" => "---\n---\nTarget.\n",
          "_posts/2020-01-03-linker.md" => "---\n---\nSee {% post_url 2020-01-02-target %}.\n"
        },
        name: "linker.md"
      )

      expect(line_for(item).notes).to include("/2020/01/02/target.html")
      expect(line_for(item).notes).not_to include("{% post_url")
    end

    # render_with_liquid: false leaves excerpt Liquid in the note as written.
    it "keeps excerpt Liquid when render_with_liquid is false" do
      item = item_from(
        { "_posts/2024-06-01-second.md" => "---\nrender_with_liquid: false\n---\nSecond post on {{ site.title }}.\n" },
        { "title" => "The Blog" },
        name: "second.md"
      )

      expect(line_for(item).notes).to eq("Second post on {{ site.title }}.")
    end

    # An excerpt that ends in a newline becomes a note with no trailing space.
    it "strips a trailing newline from excerpt notes" do
      item = item_from(
        { "_posts/2020-01-03-alpha.md" => "---\n---\nAlpha excerpt.\n" },
        name: "alpha.md"
      )

      expect(line_for(item).notes).to eq("Alpha excerpt.")
    end

    # description notes lose leading and trailing whitespace.
    it "strips leading and trailing whitespace from description notes" do
      item = page_double(data: { "title" => "T", "description" => "  A description  " })

      expect(line_for(item).notes).to eq("A description")
    end

    # A non-blank description still wins over an excerpt that contains Liquid.
    it "uses a stripped description and ignores excerpt Liquid" do
      item = item_from(
        { "_posts/2024-06-01-second.md" => "---\ndescription: \"  Front matter  \"\n---\n{{ site.title }}\n" },
        { "title" => "The Blog" },
        name: "second.md"
      )

      expect(line_for(item).notes).to eq("Front matter")
    end

    # Whitespace-only description falls through to the excerpt, then rendering
    # and strip apply.
    it "falls through a blank description to a rendered excerpt" do
      item = item_from(
        { "_posts/2024-06-01-second.md" => "---\ndescription: \"  \"\n---\nHello {{ site.title }}.\n" },
        { "title" => "The Blog" },
        name: "second.md"
      )

      expect(line_for(item).notes).to eq("Hello The Blog.")
    end

    # After strip, blank description and excerpt omit the notes part.
    it "omits notes when sources are blank after strip" do
      item = item_from({ "_posts/2020-01-03-alpha.md" => "---\n---\nIgnored.\n" }, name: "alpha.md")
      item.data["description"] = "  \n  "
      item.data["excerpt"] = "\n"

      expect(line_for(item).notes).to be_nil
    end

    # Markdown in the excerpt stays Markdown.
    it "keeps Markdown emphasis in excerpt notes" do
      item = item_from(
        { "_posts/2020-01-03-alpha.md" => "---\n---\nAlpha with *emphasis*.\n" },
        name: "alpha.md"
      )

      expect(line_for(item).notes).to eq("Alpha with *emphasis*.")
    end

    # A Liquid include in the first paragraph that produces HTML shows that HTML.
    it "shows HTML produced by a Liquid include in excerpt notes" do
      item = item_from(
        {
          "_includes/note.html" => "<em>Hi</em>",
          "_posts/2020-01-03-alpha.md" => "---\n---\n{% include note.html %}\n"
        },
        name: "alpha.md"
      )

      expect(line_for(item).notes).to eq("<em>Hi</em>")
    end

    # Skips Body.render when the excerpt is blank instead of running Liquid on whitespace.
    it "does not render Liquid for a blank excerpt" do
      allow(JekyllLlmSidecars::Body).to receive(:render).and_call_original
      item = item_from({ "_posts/2020-01-03-alpha.md" => "---\n---\nIgnored.\n" }, name: "alpha.md")
      item.data["excerpt"] = " \n "

      expect(line_for(item).notes).to be_nil
      expect(JekyllLlmSidecars::Body).not_to have_received(:render)
    end

    # Returns nil notes (not empty string) when excerpt Liquid renders to whitespace.
    it "omits notes when excerpt Liquid renders to whitespace" do
      item = item_from(
        { "_posts/2020-01-03-alpha.md" => "---\n---\n{% assign unused = 1 %}\n" },
        name: "alpha.md"
      )

      expect(line_for(item).notes).to be_nil
    end
  end
end
