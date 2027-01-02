# frozen_string_literal: true

require "spec_helper"

RSpec.describe JekyllLlmSidecars::Manifest do
  def rows_for(files, config = {})
    site = build_site(files, config)
    configuration = JekyllLlmSidecars::Configuration.new(site)
    entries = JekyllLlmSidecars::Census.call(site, configuration)
    scopes = JekyllLlmSidecars::ScopeBuilder.call(site, configuration, entries)
    [described_class.build(configuration, scopes, entries), entries]
  end

  describe ".build" do
    let(:files) do
      {
        "about.md" => page_body(title: "About"),
        "page.html" => "---\ntitle: Hi\n---\n<p>Hi</p>\n",
        "baz.md" => page_body(title: "Baz", extra: "permalink: /foo/bar/baz.html"),
        "slash.md" => page_body(title: "Slash", extra: "permalink: /foo/bar/"),
        "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [record]")
      }
    end

    it "raises when markdown_ext is missing" do
      site = build_site("about.md" => page_body(title: "About"))
      configuration = JekyllLlmSidecars::Configuration.new(site)
      entries = JekyllLlmSidecars::Census.call(site, configuration)
      scopes = JekyllLlmSidecars::ScopeBuilder.call(site, configuration, entries)
      site.config.delete("markdown_ext")

      expect { described_class.build(configuration, scopes, entries) }.to raise_error(KeyError)
    end

    it "treats a spaced markdown extension as markdown" do
      rows, = rows_for(
        { "note.markdown" => page_body(title: "Note") },
        "markdown_ext" => "md, markdown "
      )

      expect(rows.map(&:path)).to include("/note.md")
    end

    it "inserts a slash when a category permalink has none" do
      rows, = rows_for(
        { "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [news]") },
        "llm_sidecars" => { "create_category_scopes" => true, "create_llms_full_txt" => true },
        "jekyll-archives" => { "permalinks" => { "category" => "/category/:name" } }
      )
      paths = rows.map(&:path)

      expect(paths).to include("/category/news/llms.txt", "/category/news/llms-full.txt")
      expect(paths).not_to include("/category/newsllms.txt")
    end

    it "drops .html from a category permalink to make the directory" do
      rows, = rows_for(
        { "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [news]") },
        "llm_sidecars" => { "create_category_scopes" => true, "create_llms_full_txt" => true },
        "jekyll-archives" => { "permalinks" => { "category" => "/category/:name.html" } }
      )

      expect(rows.map(&:path)).to include("/category/news/llms.txt", "/category/news/llms-full.txt")
    end

    it "writes an llms_txt row per scope and no llms_full_txt row by default" do
      rows, = rows_for(files, "llm_sidecars" => { "create_category_scopes" => true })
      paths = rows.select { |row| row.kind == :llms_txt }.map(&:path)

      expect(paths).to include("/llms.txt", "/category/record/llms.txt")
      expect(rows.none? { |row| row.kind == :llms_full_txt }).to be true
      expect(rows.find { |row| row.path == "/llms.txt" }.scope.path_prefix).to eq("/")
    end

    it "omits llms_txt rows when create_llms_txt is false" do
      rows, = rows_for(
        files,
        "llm_sidecars" => {
          "create_llms_txt" => false,
          "create_llms_full_txt" => true,
          "create_category_scopes" => true
        }
      )

      expect(rows.none? { |row| row.kind == :llms_txt }).to be true
      expect(rows.select { |row| row.kind == :llms_full_txt }.map(&:path)).to include(
        "/llms-full.txt",
        "/category/record/llms-full.txt"
      )
      expect(rows.find { |row| row.path == "/llms-full.txt" }.scope.path_prefix).to eq("/")
    end

    it "puts the same Entry on each llms_txt and llms_full_txt row that lists it" do
      rows, entries = rows_for(
        files,
        "llm_sidecars" => { "create_llms_full_txt" => true, "create_category_scopes" => true }
      )
      hello = entries.find { |entry| entry.page.data["title"] == "Hello" }
      listed = rows.select { |row| %i[llms_txt llms_full_txt].include?(row.kind) && row.entries.include?(hello) }

      expect(listed.map(&:path)).to include(
        "/llms.txt",
        "/llms-full.txt",
        "/category/record/llms.txt",
        "/category/record/llms-full.txt"
      )
      expect(listed.flat_map(&:entries).grep(hello).size).to eq(listed.size)
    end

    it "keeps HTML entries on llms_txt rows and off llms_full_txt and sidecar rows" do
      rows, entries = rows_for(files, "llm_sidecars" => { "create_llms_full_txt" => true })
      html = entries.find { |entry| entry.page.relative_path == "page.html" }
      llms_txt = rows.find { |row| row.path == "/llms.txt" }
      llms_full_txt = rows.find { |row| row.path == "/llms-full.txt" }

      expect(llms_txt.entries).to include(html)
      expect(llms_full_txt.entries).not_to include(html)
      expect(rows.select { |row| row.kind == :sidecar }.flat_map(&:entries)).not_to include(html)
    end

    it "adds one sidecar per Markdown entry, swapping the extension or using index.md" do
      rows, entries = rows_for(files)
      baz = entries.find { |entry| entry.page.data["title"] == "Baz" }
      slash = entries.find { |entry| entry.page.data["title"] == "Slash" }
      sidecars = rows.select { |row| row.kind == :sidecar }

      expect(sidecars.map(&:path)).to contain_exactly(
        "/about.md", "/foo/bar/baz.md", "/foo/bar/index.md", "/record/2020/01/02/hello.md"
      )
      expect(sidecars.find { |row| row.entries == [baz] }.path).to eq("/foo/bar/baz.md")
      expect(sidecars.find { |row| row.entries == [slash] }.path).to eq("/foo/bar/index.md")
    end

    it "appends .md when the page URL has no extension" do
      rows, entries = rows_for("about.md" => page_body(title: "About", extra: "permalink: /about"))
      about = entries.find { |entry| entry.page.data["title"] == "About" }
      sidecar = rows.find { |row| row.kind == :sidecar && row.entries == [about] }

      expect(about.page.url).to eq("/about")
      expect(sidecar.path).to eq("/about.md")
    end

    it "adds no sidecar rows when create_sidecars is false" do
      rows, = rows_for(files, "llm_sidecars" => { "create_sidecars" => false, "create_llms_full_txt" => true })

      expect(rows.none? { |row| row.kind == :sidecar }).to be true
      llms_full_txt = rows.find { |row| row.path == "/llms-full.txt" }

      expect(llms_full_txt.entries.map { |entry| entry.page.relative_path }).to include("about.md")
    end

    it "fails when two scopes claim one path" do
      site = build_site("about.md" => page_body(title: "About"))
      configuration = JekyllLlmSidecars::Configuration.new(site)
      scope = JekyllLlmSidecars::Scope.new(path_prefix: "/", title: "", description: nil, entries: [])

      expect { described_class.build(configuration, [scope, scope], []) }
        .to raise_error(described_class::Collision, "duplicate output path /llms.txt")
    end
  end

  describe "#add" do
    it "fails when the path is already present" do
      manifest = described_class.new
      scope = Object.new
      row = manifest.add("/llms.txt", :llms_txt, [:entry], scope)

      expect(row.path).to eq("/llms.txt")
      expect(row.kind).to eq(:llms_txt)
      expect(row.entries).to eq([:entry])
      expect(row.scope).to equal(scope)
      expect { manifest.add("/llms.txt", :llms_full_txt, []) }
        .to raise_error(described_class::Collision, "duplicate output path /llms.txt")
    end
  end
end
