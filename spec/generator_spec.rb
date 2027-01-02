# frozen_string_literal: true

require "spec_helper"

Jekyll::Hooks.register(:site, :post_read) do |site|
  next unless site.config["page_subclass"]

  subclass = Class.new(Jekyll::Page)
  site.pages.map! do |page|
    next page unless page.name == "about.md"

    source_dir = File.dirname(page.relative_path)
    source_dir = "" if source_dir == "."
    subclass.new(site, site.source, source_dir, page.name)
  end
end

Jekyll::Hooks.register(:site, :post_read) do |site|
  site.config.delete("baseurl") if site.config["delete_baseurl"]
end

RSpec.describe JekyllLlmSidecars::Generator do
  let(:layout) { "<!DOCTYPE html><html><head><title>x</title></head><body>{{ content }}</body></html>\n" }
  let(:config) do
    {
      "title" => "The Blog",
      "description" => "A description",
      "url" => "https://example.com",
      "baseurl" => "/blog",
      "permalink" => "/:year/:month/:day/:title:output_ext",
      "collections" => { "garden" => { "output" => true } },
      "llm_sidecars" => {
        "create_llms_full_txt" => true,
        "create_category_scopes" => true,
        "create_collection_scopes" => true,
        "included_collections" => %w[posts garden]
      }
    }
  end
  let(:files) do
    {
      "_layouts/default.html" => layout,
      "_posts/2020-01-04-later.md" => <<~MARKDOWN,
        ---
        layout: default
        description: "Line one\\nLine two"
        ---
        Later body.
      MARKDOWN
      "_posts/2020-01-03-alpha.md" => <<~MARKDOWN,
        ---
        layout: default
        categories: [record]
        ---
        Alpha excerpt.
      MARKDOWN
      "_posts/2020-01-03-beta.md" => <<~MARKDOWN,
        ---
        layout: default
        ---
        Beta excerpt.

        More.
      MARKDOWN
      "my-page.md" => <<~MARKDOWN,
        ---
        layout: default
        ---
        Page body.
      MARKDOWN
      "page.html" => <<~HTML,
        ---
        layout: default
        title: Hi
        ---
        <p>Hi</p>
      HTML
      "_garden/note.md" => <<~MARKDOWN,
        ---
        layout: default
        title: Note
        ---
        Garden body.
      MARKDOWN
      "liquid.md" => <<~MARKDOWN,
        ---
        layout: default
        title: Liquid
        ---
        Hello {{ page.title }}
      MARKDOWN
      "frozen.md" => <<~MARKDOWN
        ---
        layout: default
        title: Frozen
        render_with_liquid: false
        ---
        Hello {{ page.title }}
      MARKDOWN
    }
  end

  def root_llms_txt
    alpha = "- [Alpha](https://example.com/blog/2020/01/03/alpha.md): Alpha excerpt."
    <<~TEXT
      # The Blog

      > A description

      ## Posts

      - [Later](https://example.com/blog/2020/01/04/later.md): Line one Line two
      #{alpha}
      - [Beta](https://example.com/blog/2020/01/03/beta.md): Beta excerpt.

      ## Pages

      - [Frozen](https://example.com/blog/frozen.md)
      - [Liquid](https://example.com/blog/liquid.md)
      - [my-page.md](https://example.com/blog/my-page.md)
      - [Hi](https://example.com/blog/page.html)

      ## Garden

      - [Note](https://example.com/blog/garden/note.md): Garden body.
    TEXT
  end

  def category_llms_txt
    <<~TEXT
      # record

      > Category: record

      ## Posts

      - [Alpha](https://example.com/blog/2020/01/03/alpha.md): Alpha excerpt.
    TEXT
  end

  def garden_llms_txt
    <<~TEXT
      # garden

      > Collection: garden

      ## Garden

      - [Note](https://example.com/blog/garden/note.md): Garden body.
    TEXT
  end

  def root_llms_full_txt
    <<~TEXT
      # The Blog

      > A description

      # Later

      2020-01-04

      Source: https://example.com/blog/2020/01/04/later.html

      Later body.

      # Alpha

      2020-01-03

      Source: https://example.com/blog/2020/01/03/alpha.html

      Alpha excerpt.

      # Beta

      2020-01-03

      Source: https://example.com/blog/2020/01/03/beta.html

      Beta excerpt.

      More.

      # Frozen

      Source: https://example.com/blog/frozen.html

      Hello {{ page.title }}

      # Liquid

      Source: https://example.com/blog/liquid.html

      Hello Liquid

      # my-page.md

      Source: https://example.com/blog/my-page.html

      Page body.

      # Note

      Source: https://example.com/blog/garden/note.html

      Garden body.
    TEXT
  end

  describe "#generate" do
    it "writes the root, category, and collection llms.txt files" do
      site = process_site(files, config)

      expect(read_dest(site, "/llms.txt")).to eq(root_llms_txt)
      expect(read_dest(site, "/category/record/llms.txt")).to eq(category_llms_txt)
      expect(read_dest(site, "/garden/llms.txt")).to eq(garden_llms_txt)
    end

    it "writes a post sidecar with the title and the filename date" do
      site = process_site(files, config)

      expect(read_dest(site, "/2020/01/04/later.md")).to eq("# Later\n\n2020-01-04\n\nLater body.\n")
    end

    it "keeps a source H1 under the preamble" do
      site = process_site(
        { "_posts/2020-01-04-echo.md" => "---\ntitle: Echo\n---\n# Echo\n\nAfter.\n" },
        "url" => "https://example.com",
        "permalink" => "/:year/:month/:day/:title:output_ext"
      )

      expect(read_dest(site, "/2020/01/04/echo.md")).to eq("# Echo\n\n2020-01-04\n\n# Echo\n\nAfter.\n")
    end

    it "writes sidecars and joins llms-full.txt bodies with two newlines" do
      site = process_site(files, config)

      expect(read_dest(site, "/llms-full.txt")).to eq(root_llms_full_txt)
      expect(read_dest(site, "/liquid.md")).to eq("# Liquid\n\nHello Liquid\n")
      expect(read_dest(site, "/frozen.md")).to eq("# Frozen\n\nHello {{ page.title }}\n")
      expect(read_dest(site, "/my-page.md")).to eq("# my-page.md\n\nPage body.\n")
      head = read_dest(site, "/my-page.html")[%r{<head>.*?</head>}m]
      expect(head).to include(
        '<link rel="alternate" type="text/markdown" href="https://example.com/blog/my-page.md">'
      )
    end

    it "leaves a blank line between sidecar bodies that already end in a newline" do
      site = process_site(
        {
          "a.md" => "---\ntitle: A\n---\nA\n",
          "b.md" => "---\ntitle: B\n---\nB\n"
        },
        "url" => "https://example.com",
        "llm_sidecars" => { "create_llms_full_txt" => true }
      )

      expect(read_dest(site, "/llms-full.txt")).to eq(
        "#\n\n# A\n\nSource: https://example.com/a.html\n\nA\n\n# B\n\nSource: https://example.com/b.html\n\nB\n"
      )
    end

    it "joins sidecar bodies that do not end in a newline with two newlines" do
      site = process_site(
        {
          "a.md" => "---\ntitle: A\n---\nA",
          "b.md" => "---\ntitle: B\n---\nB"
        },
        "url" => "https://example.com",
        "llm_sidecars" => { "create_llms_full_txt" => true }
      )

      expect(read_dest(site, "/llms-full.txt")).to eq(
        "#\n\n# A\n\nSource: https://example.com/a.html\n\nA\n\n# B\n\nSource: https://example.com/b.html\n\nB\n"
      )
    end

    it "starts each document in a category llms-full.txt with that document's title" do
      site = process_site(
        {
          "_posts/2020-01-03-alpha.md" => "---\ntitle: Alpha\ncategories: [essay]\n---\nA\n",
          "_posts/2020-01-04-beta.md" => "---\ntitle: Beta\ncategories: [essay]\n---\nB\n\n"
        },
        "url" => "https://example.com",
        "llm_sidecars" => { "create_llms_full_txt" => true, "create_category_scopes" => true }
      )
      beta = "# Beta\n\n2020-01-04\n\nSource: https://example.com/essay/2020/01/04/beta.html\n\nB"
      alpha = "# Alpha\n\n2020-01-03\n\nSource: https://example.com/essay/2020/01/03/alpha.html\n\nA"

      expect(read_dest(site, "/category/essay/llms-full.txt")).to eq(
        "# essay\n\n> Category: essay\n\n#{beta}\n\n#{alpha}\n"
      )
      expect(read_dest(site, "/llms-full.txt")).to eq("#\n\n#{beta}\n\n#{alpha}\n")
    end

    it "runs the body computer once per Markdown document" do
      allow(JekyllLlmSidecars::Body).to receive(:call).and_call_original

      process_site(files, config)

      markdown_docs = files.keys.count { |path| path.end_with?(".md") && !path.start_with?("_layouts") }

      expect(JekyllLlmSidecars::Body).to have_received(:call).exactly(markdown_docs).times
    end

    # Computes each page's preamble once and Summary.line once across sidecars and multiple llms-full.txt files.
    it "runs Preamble.call once per Markdown document and Summary.line once per document" do
      allow(JekyllLlmSidecars::Preamble).to receive(:call).and_call_original
      allow(JekyllLlmSidecars::Summary).to receive(:line).and_call_original

      process_site(files, config)

      markdown_docs = files.keys.count { |path| path.end_with?(".md") && !path.start_with?("_layouts") }
      all_docs = files.keys.count { |path| !path.start_with?("_layouts") }

      expect(JekyllLlmSidecars::Preamble).to have_received(:call).exactly(markdown_docs).times
      expect(JekyllLlmSidecars::Summary).to have_received(:line).exactly(all_docs).times
    end

    # Formats posts with author, H2 sections, and Source URLs in llms-full.txt while keeping sidecars unchanged.
    it "writes post author, H2 body sections, and Source URLs in llms-full.txt without changing sidecars" do
      post = "---\ntitle: Hello, World\nauthor: Ada\ncategories: [meta]\n---\nFirst.\n\n## Why a blog\n\nBecause.\n"
      site = process_site(
        { "_posts/2024-05-01-hello-world.md" => post, "about.md" => "---\ntitle: About\n---\n## Who\n\nMe.\n" },
        "title" => "Example Blog", "description" => "Notes on things.",
        "url" => "https://example.com", "llm_sidecars" => { "create_llms_full_txt" => true }
      )
      expected = <<~TEXT
        # Example Blog

        > Notes on things.

        # Hello, World

        2024-05-01 - Ada

        Source: https://example.com/meta/2024/05/01/hello-world.html

        First.

        ## Why a blog

        Because.

        # About

        Source: https://example.com/about.html

        ## Who

        Me.
      TEXT

      expect(read_dest(site, "/llms-full.txt")).to eq(expected)
      expect(read_dest(site, "/meta/2024/05/01/hello-world.md")).to eq(
        "# Hello, World\n\n2024-05-01 - Ada\n\nFirst.\n\n## Why a blog\n\nBecause.\n"
      )
      expect(read_dest(site, "/about.md")).to eq("# About\n\n## Who\n\nMe.\n")
    end

    # Applies the matching llms.txt scope header to collection and custom-scope llms-full.txt files.
    it "writes scope headers and page blocks for collection and custom-scope llms-full.txt files" do
      saved = JekyllLlmSidecars.scope_builders.dup
      JekyllLlmSidecars.scope_builders.clear
      JekyllLlmSidecars.register_scope_builder do |_site, _cfg, entries|
        [JekyllLlmSidecars::Scope.new(path_prefix: "/custom/", title: "custom", description: "Custom: all",
                                      entries: entries)]
      end
      opts = {
        "create_llms_full_txt" => true, "create_collection_scopes" => true,
        "include_pages" => false, "included_collections" => %w[garden]
      }
      site = process_site(
        { "_garden/note.md" => "---\ntitle: Note\n---\nGarden body.\n" },
        "url" => "https://example.com", "collections" => { "garden" => { "output" => true } }, "llm_sidecars" => opts
      )
      block = "# Note\n\nSource: https://example.com/garden/note.html\n\nGarden body.\n"

      expect(read_dest(site, "/garden/llms-full.txt")).to eq("# garden\n\n> Collection: garden\n\n#{block}")
      expect(read_dest(site, "/custom/llms-full.txt")).to eq("# custom\n\n> Custom: all\n\n#{block}")
    ensure
      JekyllLlmSidecars.scope_builders.replace(saved)
    end

    it "writes an empty H1 and blockquote in llms-full.txt when title is missing" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "description" => "Only description", "url" => "https://example.com",
        "llm_sidecars" => { "create_llms_full_txt" => true }
      )

      expect(read_dest(site, "/llms-full.txt")).to eq(
        "#\n\n> Only description\n\n# A\n\nSource: https://example.com/a.html\n\nA\n"
      )
    end

    it "omits the blockquote in llms-full.txt when description is missing" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "title" => "Only Title", "url" => "https://example.com",
        "llm_sidecars" => { "create_llms_full_txt" => true }
      )

      expect(read_dest(site, "/llms-full.txt")).to eq(
        "# Only Title\n\n# A\n\nSource: https://example.com/a.html\n\nA\n"
      )
    end

    it "omits the body paragraph for an empty-body page in llms-full.txt" do
      site = process_site(
        {
          "a.md" => "---\ntitle: Empty\n---\n",
          "b.md" => "---\ntitle: Blank\n---\n\n\n",
          "c.md" => "---\ntitle: Multi\n---\nBody\n\n\n"
        },
        "title" => "T", "url" => "https://example.com", "llm_sidecars" => { "create_llms_full_txt" => true }
      )

      expect(read_dest(site, "/llms-full.txt")).to eq(
        "# T\n\n# Empty\n\nSource: https://example.com/a.html\n\n" \
        "# Blank\n\nSource: https://example.com/b.html\n\n" \
        "# Multi\n\nSource: https://example.com/c.html\n\nBody\n"
      )
    end

    it "writes only the scope header in llms-full.txt when a site has only HTML pages" do
      site = process_site(
        { "page.html" => "---\ntitle: Hi\n---\n<p>Hi</p>\n" },
        "title" => "T", "description" => "Desc\n", "llm_sidecars" => { "create_llms_full_txt" => true }
      )

      expect(read_dest(site, "/llms-full.txt")).to eq("# T\n\n> Desc\n")
    end

    it "trims trailing newlines from the site title and description in llms-full.txt and llms.txt" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "title" => "T\n", "description" => "D\n", "url" => "https://example.com",
        "llm_sidecars" => { "create_llms_full_txt" => true }
      )

      expect(read_dest(site, "/llms-full.txt")).to eq(
        "# T\n\n> D\n\n# A\n\nSource: https://example.com/a.html\n\nA\n"
      )
      expect(read_dest(site, "/llms.txt")).to eq(
        "# T\n\n> D\n\n## Pages\n\n- [A](https://example.com/a.md)\n"
      )
    end

    it "ends an empty llms.txt with one newline when the site description ends in a newline" do
      site = process_site({}, "title" => "T", "description" => "D\n")

      expect(read_dest(site, "/llms.txt")).to eq("# T\n\n> D\n")
    end

    it "ends empty llms.txt and llms-full.txt with one newline when title ends in a newline" do
      site = process_site({}, "title" => "T\n", "llm_sidecars" => { "create_llms_full_txt" => true })

      expect(read_dest(site, "/llms.txt")).to eq("# T\n")
      expect(read_dest(site, "/llms-full.txt")).to eq("# T\n")
    end

    # Formats Source URLs using the HTML page URL with the same baseurl and escaping rules as llms.txt.
    it "formats Source URLs in llms-full.txt like llms.txt links even when sidecars are disabled" do
      site = process_site(
        {
          "my page.md" => "---\ntitle: Spaced\n---\nS\n",
          "café.md" => "---\ntitle: Cafe\n---\nC\n",
          "q.md" => "---\ntitle: Query\npermalink: /a%3Fb/\n---\nQ\n",
          "r.md" => "---\ntitle: Raw\npermalink: /c?d.html\n---\nR\n"
        },
        "url" => "https://example.com", "baseurl" => "blog",
        "llm_sidecars" => { "create_sidecars" => false, "create_llms_full_txt" => true }
      )
      llms_full_txt = read_dest(site, "/llms-full.txt")

      expect(llms_full_txt).to include("Source: https://example.com/blog/my%20page.html")
      expect(llms_full_txt).to include("Source: https://example.com/blog/caf%C3%A9.html")
      expect(llms_full_txt).to include("Source: https://example.com/blog/a%3Fb/")
      expect(llms_full_txt).to include("Source: https://example.com/blog/c%3Fd.html")
    end

    it "keeps an HTML page on its own URL when that page sorts first" do
      site = process_site(
        {
          "a.html" => "---\ntitle: A\n---\n<p>A</p>\n",
          "z.md" => "---\ntitle: Z\n---\nZ\n"
        },
        "url" => "https://example.com"
      )
      text = read_dest(site, "/llms.txt")

      expect(text).to include("](https://example.com/a.html)")
      expect(text).to include("](https://example.com/z.md)")
      expect(File.exist?(File.join(site.dest, "a.md"))).to be false
      expect(read_dest(site, "/z.md")).to eq("# Z\n\nZ\n")
    end

    it "joins a missing baseurl as an empty string" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "url" => "https://example.com"
      )

      expect(read_dest(site, "/llms.txt")).to include("](https://example.com/a.md)")
    end

    it "joins a missing url and baseurl as the path" do
      site = process_site("a.md" => "---\ntitle: A\n---\nA\n")

      expect(read_dest(site, "/llms.txt")).to include("](/a.md)")
    end

    it "joins a deleted baseurl key as an empty string" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "url" => "https://example.com",
        "delete_baseurl" => true
      )

      expect(read_dest(site, "/llms.txt")).to include("](https://example.com/a.md)")
    end

    # Plugin links must match Jekyll's absolute_url filter, including a
    # baseurl written without a leading slash or with a trailing one.
    it "matches absolute_url when baseurl has no leading slash" do
      site = process_site(
        {
          "_layouts/default.html" => layout,
          "a.md" => "---\nlayout: default\ntitle: A\n---\nA\n"
        },
        "url" => "https://example.com",
        "baseurl" => "blog"
      )
      href = "https://example.com/blog/a.md"
      head = read_dest(site, "/a.html")[%r{<head>.*?</head>}m]

      expect(read_dest(site, "/llms.txt")).to include("](#{href})")
      expect(head).to include(%(<link rel="alternate" type="text/markdown" href="#{href}">))
    end

    it "matches absolute_url when baseurl has a trailing slash" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "url" => "https://example.com",
        "baseurl" => "/blog/"
      )

      expect(read_dest(site, "/llms.txt")).to include("](https://example.com/blog/a.md)")
      expect(read_dest(site, "/llms.txt")).not_to include("](https://example.com/blog//a.md)")
    end

    it "matches absolute_url when baseurl is a regular subdirectory" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "url" => "https://example.com",
        "baseurl" => "/blog"
      )

      expect(read_dest(site, "/llms.txt")).to include("](https://example.com/blog/a.md)")
    end

    it "matches absolute_url when baseurl is an empty string" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "url" => "https://example.com",
        "baseurl" => ""
      )

      expect(read_dest(site, "/llms.txt")).to include("](https://example.com/a.md)")
    end

    it "keeps links root-relative when url is unset and baseurl has no leading slash" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "baseurl" => "blog"
      )

      expect(read_dest(site, "/llms.txt")).to include("](/blog/a.md)")
    end

    it "keeps escaped characters when baseurl has no leading slash" do
      site = process_site(
        { "my page.md" => "---\ntitle: Spaced\n---\nPage body.\n" },
        "url" => "https://example.com",
        "baseurl" => "blog"
      )

      expect(read_dest(site, "/llms.txt")).to include("](https://example.com/blog/my%20page.md)")
    end

    it "keeps Jekyll's double slash when url ends in a slash" do
      site = process_site(
        { "a.md" => "---\ntitle: A\n---\nA\n" },
        "url" => "https://example.com/",
        "baseurl" => "/blog"
      )

      expect(read_dest(site, "/llms.txt")).to include("](https://example.com//blog/a.md)")
    end

    it "adds no generated files to site.static_files" do
      site = process_site(
        {
          "a.md" => "---\ntitle: A\n---\nA\n",
          "pic.txt" => "pic"
        },
        "url" => "https://example.com"
      )

      expect(site.static_files.map(&:relative_path)).to eq(["/pic.txt"])
    end

    it "orders other collections by label" do
      site = process_site(
        {
          "_zeta/a.md" => "---\ntitle: A\n---\nA\n",
          "_alpha/b.md" => "---\ntitle: B\n---\nB\n"
        },
        "collections" => {
          "zeta" => { "output" => true },
          "alpha" => { "output" => true }
        },
        "llm_sidecars" => {
          "create_collection_scopes" => true,
          "include_pages" => false,
          "included_collections" => %w[alpha zeta]
        },
        "title" => "T"
      )
      text = read_dest(site, "/llms.txt")

      expect(text.index("## Alpha")).to be < text.index("## Zeta")
    end

    it "lists a page subclass under Pages" do
      site = process_site(
        { "about.md" => page_body(title: "About") },
        "url" => "https://example.com",
        "page_subclass" => true
      )
      text = read_dest(site, "/llms.txt")

      expect(text).to include("## Pages")
      expect(text).to include("](https://example.com/about.md)")
      expect(site.pages.find { |page| page.name == "about.md" }).to be_a(Jekyll::Page)
      expect(site.pages.find { |page| page.name == "about.md" }.class).not_to eq(Jekyll::Page)
    end

    it "renders a highlight tag into the sidecar" do
      site = process_site(
        {
          "marked.md" => <<~MARKDOWN
            ---
            title: Marked
            ---
            {% highlight ruby %}
            puts :hi
            {% endhighlight %}
          MARKDOWN
        },
        "url" => "https://example.com"
      )

      sidecar = read_dest(site, "/marked.md")

      expect(sidecar).not_to include("{% highlight")
      expect(sidecar).to include('class="highlight"', 'class="language-ruby"')
      expect(sidecar.gsub(/<[^>]+>/, "")).to include("puts :hi")
    end

    it "renders an include tag into the sidecar" do
      site = process_site(
        {
          "_includes/snippet.md" => "From the include.",
          "marked.md" => <<~MARKDOWN
            ---
            title: Marked
            ---
            {% include snippet.md %}
          MARKDOWN
        },
        "url" => "https://example.com"
      )

      expect(read_dest(site, "/marked.md")).to include("From the include.")
    end

    it "renders relative_url with the site baseurl" do
      site = process_site(
        {
          "marked.md" => <<~MARKDOWN
            ---
            title: Marked
            ---
            {{ "/x" | relative_url }}
          MARKDOWN
        },
        "url" => "https://example.com",
        "baseurl" => "/blog"
      )

      expect(read_dest(site, "/marked.md")).to include("/blog/x")
    end

    it "writes an empty H1 and no blockquote when the site title and description are missing" do
      site = process_site(
        { "my-page.md" => "---\n---\nPage body.\n" },
        "url" => "https://example.com"
      )
      text = read_dest(site, "/llms.txt")

      expect(text.lines.first).to eq("#\n")
      expect(text).not_to include(">")
      expect(text).to include("](https://example.com/my-page.md)")
    end

    context "when included_collections names an output false collection" do
      def unpublished_notes_site
        saved = JekyllLlmSidecars.scope_builders.dup
        JekyllLlmSidecars.scope_builders.clear
        JekyllLlmSidecars.register_scope_builder do |_site, _configuration, entries|
          [
            JekyllLlmSidecars::Scope.new(
              path_prefix: "/custom/",
              title: "custom",
              description: "Custom: all",
              entries: entries
            )
          ]
        end
        process_site(
          {
            "index.md" => "---\ntitle: Home\n---\nHello\n",
            "_posts/2020-01-02-hello.md" => "---\ntitle: Hello\ncategories: [news]\n---\nPost body.\n",
            "_notes/secret.md" => "---\ntitle: Private note\ncategories: [news]\n---\nNot meant to be published.\n"
          },
          "title" => "T",
          "url" => "https://example.com",
          "collections" => { "notes" => { "output" => false } },
          "llm_sidecars" => {
            "create_llms_full_txt" => true,
            "create_category_scopes" => true,
            "create_collection_scopes" => true,
            "included_collections" => %w[posts notes]
          }
        )
      ensure
        JekyllLlmSidecars.scope_builders.replace(saved)
      end

      it "writes no sidecar for the unpublished document" do
        site = unpublished_notes_site

        expect(File.exist?(File.join(site.dest, "notes/secret.md"))).to be false
      end

      it "omits the unpublished document from llms.txt and keeps published pages" do
        text = read_dest(unpublished_notes_site, "/llms.txt")

        expect(text).not_to include("Private note")
        expect(text).not_to include("notes/secret.md")
        expect(text).to include("Home")
        expect(text).to include("Hello")
      end

      it "omits the unpublished document from llms-full.txt" do
        text = read_dest(unpublished_notes_site, "/llms-full.txt")

        expect(text).not_to include("Not meant to be published.")
        expect(text).to include("Hello")
      end

      it "omits the unpublished document from category, collection, and custom scopes" do
        site = unpublished_notes_site

        expect(read_dest(site, "/category/news/llms.txt")).not_to include("Private note")
        expect(File.exist?(File.join(site.dest, "notes/llms.txt"))).to be false
        expect(read_dest(site, "/custom/llms.txt")).not_to include("Private note")
      end
    end

    # A permalink that encoded '?' as %3F must keep that encoding in public
    # hrefs. Unescaping then calling URL.escape_path turns %3F into a query '?'.
    it "keeps a reserved percent-encoding in sidecar links when the permalink encoded a question mark" do
      site = process_site(
        {
          "_layouts/default.html" => layout,
          "a.md" => "---\nlayout: default\npermalink: /a%3Fb/\n---\nPage body.\n"
        },
        "url" => "https://example.com"
      )
      href = "https://example.com/a%3Fb/index.md"
      head = read_dest(site, "/a?b/index.html")[%r{<head>.*?</head>}m]

      expect(File.exist?(File.join(site.dest, "a?b/index.md"))).to be true
      expect(read_dest(site, "/llms.txt")).to include("](#{href})")
      expect(read_dest(site, "/llms.txt")).not_to include("](https://example.com/a?b/index.md)")
      expect(head).to include(%(<link rel="alternate" type="text/markdown" href="#{href}">))
    end

    it "writes a decoded sidecar and escaped links when the source name has a space" do
      site = process_site(
        {
          "_layouts/default.html" => layout,
          "my page.md" => "---\nlayout: default\n---\nPage body.\n"
        },
        "url" => "https://example.com"
      )
      href = "https://example.com/my%20page.md"
      head = read_dest(site, "/my page.html")[%r{<head>.*?</head>}m]

      expect(File.exist?(File.join(site.dest, "my page.md"))).to be true
      expect(File.exist?(File.join(site.dest, "my%20page.md"))).to be false
      expect(read_dest(site, "/llms.txt")).to include("](#{href})")
      expect(head).to include(%(<link rel="alternate" type="text/markdown" href="#{href}">))
    end

    it "writes a decoded sidecar and escaped links when the source name has non-ASCII" do
      site = process_site(
        {
          "_layouts/default.html" => layout,
          "café.md" => "---\nlayout: default\n---\nPage body.\n"
        },
        "url" => "https://example.com"
      )
      href = "https://example.com/caf%C3%A9.md"
      head = read_dest(site, "/café.html")[%r{<head>.*?</head>}m]

      expect(File.exist?(File.join(site.dest, "café.md"))).to be true
      expect(File.exist?(File.join(site.dest, "caf%C3%A9.md"))).to be false
      expect(read_dest(site, "/llms.txt")).to include("](#{href})")
      expect(head).to include(%(<link rel="alternate" type="text/markdown" href="#{href}">))
    end

    it "writes a decoded sidecar and escaped links for a permalink with spaces and non-ASCII" do
      site = process_site(
        {
          "_layouts/default.html" => layout,
          "a.md" => "---\nlayout: default\npermalink: /my café/\n---\nPage body.\n"
        },
        "url" => "https://example.com"
      )
      href = "https://example.com/my%20caf%C3%A9/index.md"
      head = read_dest(site, "/my café/index.html")[%r{<head>.*?</head>}m]

      expect(File.exist?(File.join(site.dest, "my café/index.md"))).to be true
      expect(read_dest(site, "/llms.txt")).to include("](#{href})")
      expect(head).to include(%(<link rel="alternate" type="text/markdown" href="#{href}">))
    end

    it "escapes a fallback HTML page URL that a permalink left unescaped" do
      site = process_site(
        { "two.html" => "---\ntitle: Two\npermalink: /a b.html\n---\n<p>Two</p>\n" },
        "url" => "https://example.com"
      )

      expect(read_dest(site, "/llms.txt")).to include("](https://example.com/a%20b.html)")
    end

    # Addressable leaves a raw '?' as a query. href_path must encode it so the
    # public link stays a path, matching the existing %3F contract.
    it "escapes a fallback HTML page URL that a permalink left with a raw question mark" do
      site = process_site(
        { "two.html" => "---\ntitle: Two\npermalink: /a?b.html\n---\n<p>Two</p>\n" },
        "url" => "https://example.com"
      )

      expect(read_dest(site, "/llms.txt")).to include("](https://example.com/a%3Fb.html)")
      expect(read_dest(site, "/llms.txt")).not_to include("](https://example.com/a?b.html)")
    end

    it "warns and leaves a page that already occupies the sidecar path" do
      allow(Jekyll.logger).to receive(:warn).and_call_original
      expect(Jekyll.logger).to receive(:warn).with(
        "Jekyll LLM Sidecars:",
        "Skipping sidecar /about.md because that file already exists"
      ).and_call_original

      site = process_site(
        {
          "_layouts/default.html" => layout,
          "about.md" => "---\nlayout: default\npermalink: /about.md\n---\nSource body.\n"
        },
        "url" => "https://example.com"
      )
      written = read_dest(site, "/about.md")

      expect(written).to include("<html>")
      expect(written).to include("Source body.")
      expect(written).not_to include("# about.md")
      expect(written).not_to include("text/markdown")
      expect(read_dest(site, "/llms.txt")).to include("[about.md](https://example.com/about.md)")
    end

    it "warns and leaves a decoded sidecar path occupied by another page" do
      allow(Jekyll.logger).to receive(:warn).and_call_original
      expect(Jekyll.logger).to receive(:warn).with(
        "Jekyll LLM Sidecars:", a_string_including("Skipping sidecar")
      ).once.and_call_original

      site = process_site(
        {
          "_layouts/default.html" => layout,
          "café.md" => "---\nlayout: default\n---\nCafé body.\n",
          "occ.html" => "---\nlayout: default\npermalink: /café.md\n---\n<p>Occupant</p>\n"
        },
        "url" => "https://example.com"
      )
      occupant = read_dest(site, "/café.md")

      expect(occupant).to include("<p>Occupant</p>")
      expect(occupant).not_to include("Café body.")
      expect(File.exist?(File.join(site.dest, "caf%C3%A9.md"))).to be false
      expect(read_dest(site, "/café.html")[%r{<head>.*?</head>}m]).not_to include("text/markdown")
      expect(read_dest(site, "/llms.txt")).to include("[café.md](https://example.com/caf%C3%A9.html)")
    end

    it "writes category scope files beside an archive page that ends in .html" do
      site = process_site(
        {
          "news.html" => "---\npermalink: /category/news.html\n---\nArchive\n",
          "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [news]")
        },
        "llm_sidecars" => { "create_category_scopes" => true },
        "jekyll-archives" => { "permalinks" => { "category" => "/category/:name.html" } }
      )

      expect(read_dest(site, "/category/news.html")).to eq("Archive\n")
      expect(read_dest(site, "/category/news/llms.txt")).to start_with("# news\n")
    end

    # A file and a directory cannot share a name, so this scope has nowhere to go.
    it "warns and skips a scope when Jekyll writes a file where its directory must go" do
      allow(Jekyll.logger).to receive(:warn).and_call_original
      expect(Jekyll.logger).to receive(:warn).with(
        "Jekyll LLM Sidecars:", "Skipping /category/news/llms.txt because /category/news is a file"
      ).and_call_original

      site = process_site(
        {
          "category/news" => "Archive\n",
          "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [news, other]")
        },
        "llm_sidecars" => { "create_category_scopes" => true },
        "jekyll-archives" => { "permalinks" => { "category" => "/category/:name" } }
      )

      expect(read_dest(site, "/category/news")).to eq("Archive\n")
      expect(read_dest(site, "/category/other/llms.txt")).to start_with("# other\n")
      expect(read_dest(site, "/llms.txt")).to include("[Hello]")
    end

    it "warns and skips a scope nested below a file that Jekyll writes" do
      allow(Jekyll.logger).to receive(:warn).and_call_original
      expect(Jekyll.logger).to receive(:warn).with(
        "Jekyll LLM Sidecars:", "Skipping /category/news/all/posts/llms.txt because /category/news is a file"
      ).and_call_original

      site = process_site(
        {
          "category/news" => "Archive\n",
          "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [news]")
        },
        "llm_sidecars" => { "create_category_scopes" => true },
        "jekyll-archives" => { "permalinks" => { "category" => "/category/:name/all/posts/" } }
      )

      expect(read_dest(site, "/category/news")).to eq("Archive\n")
      expect(read_dest(site, "/llms.txt")).to include("[Hello]")
    end

    it "warns and skips a scope when an encoded slash puts it below a file that Jekyll writes" do
      allow(Jekyll.logger).to receive(:warn).and_call_original
      expect(Jekyll.logger).to receive(:warn).with(
        "Jekyll LLM Sidecars:", "Skipping /category/all%2Fnews/llms.txt because /category/all is a file"
      ).and_call_original

      site = process_site(
        {
          "category/all" => "Archive\n",
          "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [news]")
        },
        "llm_sidecars" => { "create_category_scopes" => true },
        "jekyll-archives" => { "permalinks" => { "category" => "/category/all%2F:name/" } }
      )

      expect(read_dest(site, "/category/all")).to eq("Archive\n")
      expect(read_dest(site, "/llms.txt")).to include("[Hello]")
    end

    it "still writes llms.txt when a source file already occupies that destination" do
      site = process_site(
        {
          "llms.txt" => "source llms.txt\n",
          "about.md" => "---\ntitle: About\n---\nAbout body.\n"
        },
        "url" => "https://example.com"
      )

      expect(read_dest(site, "/llms.txt")).to include("[About](https://example.com/about.md)")
      expect(read_dest(site, "/llms.txt")).not_to include("source llms.txt")
    end

    # Hard-break upgrade path: removed config keys and removed llms front matter
    # warn and do not take effect during a full Jekyll build.
    it "warns and ignores removed config keys and removed llms front matter during a build" do
      warnings = []
      allow(Jekyll.logger).to receive(:warn) { |*args| warnings << args }
      legacy = {
        "create_markdown" => false, "create_llms_full" => true, "include_categories" => true,
        "include_collections" => true, "include_paths" => %w[garden], "exclude_paths" => ["/about.md"]
      }
      site = process_site(
        {
          "about.md" => "---\ntitle: About\nllms: false\n---\nAbout body.\n",
          "_posts/2020-01-02-hello.md" => "---\ntitle: Hello\ncategories: [news]\n---\nPost.\n",
          "_garden/note.md" => "---\ntitle: Note\n---\nGarden.\n"
        },
        "url" => "https://example.com", "collections" => { "garden" => { "output" => true } }, "llm_sidecars" => legacy
      )
      absent = %w[llms-full.txt category/news/llms.txt garden/llms.txt].map { |p| File.exist?(File.join(site.dest, p)) }

      # One warning per removed config key, then one for the llms front matter in about.md.
      expect(warnings.map { |(_, text)| text[/"(\w+)".* was removed/, 1] }).to eq([*legacy.keys, "llms"])
      expect(File.exist?(File.join(site.dest, "about.md"))).to be true
      expect(absent).to eq([false, false, false])
      expect(read_dest(site, "/llms.txt")).to include("About", "Hello")
      expect(read_dest(site, "/llms.txt")).not_to include("Note")
    end
  end
end
