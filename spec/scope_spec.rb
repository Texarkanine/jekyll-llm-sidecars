# frozen_string_literal: true

require "date"
require "spec_helper"

RSpec.describe JekyllLlmSidecars::ScopeBuilder do
  around do |example|
    saved = JekyllLlmSidecars.scope_builders.dup
    JekyllLlmSidecars.scope_builders.clear
    example.run
  ensure
    JekyllLlmSidecars.scope_builders.replace(saved)
  end

  def entries_for(site)
    JekyllLlmSidecars::Census.call(site, JekyllLlmSidecars::Configuration.new(site))
  end

  def scopes_for(site)
    described_class.call(site, JekyllLlmSidecars::Configuration.new(site), entries_for(site))
  end

  def scope_at(scopes, prefix)
    scopes.find { |scope| scope.path_prefix == prefix }
  end

  describe ".call" do
    it "uses the site title and description on the root scope" do
      site = build_site(
        { "about.md" => page_body(title: "About") },
        "title" => "The Blog",
        "description" => "Notes"
      )
      root = scope_at(scopes_for(site), "/")

      expect(root.title).to eq("The Blog")
      expect(root.description).to eq("Notes")
    end

    it "omits a whitespace-only description" do
      site = build_site({ "about.md" => page_body(title: "About") }, "title" => "The Blog", "description" => "   ")

      expect(scope_at(scopes_for(site), "/").description).to be_nil
    end

    it "strips surrounding whitespace and trailing newlines from a description" do
      site = build_site(
        { "about.md" => page_body(title: "About") },
        "title" => "The Blog",
        "description" => " Notes\n"
      )

      expect(scope_at(scopes_for(site), "/").description).to eq("Notes")
    end

    it "strips surrounding whitespace and trailing newlines from a title" do
      site = build_site(
        { "about.md" => page_body(title: "About") },
        "title" => " The Blog\n"
      )

      expect(scope_at(scopes_for(site), "/").title).to eq("The Blog")
    end

    it "coerces a non-string description to a string" do
      site = build_site(
        { "about.md" => page_body(title: "About") },
        "title" => "The Blog",
        "description" => 42
      )

      expect(scope_at(scopes_for(site), "/").description).to eq("42")
    end

    it "leaves the root title empty and omits the description when they are missing" do
      site = build_site("about.md" => page_body(title: "About"))
      root = scope_at(scopes_for(site), "/")

      expect(root.title).to eq("")
      expect(root.description).to be_nil
    end

    def scoped_paths(items)
      entries = items.map do |item|
        JekyllLlmSidecars::Entry.new(
          page: item,
          summary_computer: ->(_) {},
          body_computer: ->(_) {},
          preamble_computer: ->(_) {}
        )
      end
      scope = JekyllLlmSidecars::Scope.new(path_prefix: "/", title: "", description: nil, entries: entries)
      scope.entries.map { |entry| entry.page.relative_path }
    end

    it "sorts an undated page with an epoch-dated document by path" do
      undated = instance_double(Jekyll::Page, relative_path: "a.md")
      dated = instance_double(Jekyll::Document, relative_path: "b.md", date: Time.at(0))

      expect(scoped_paths([undated, dated])).to eq(%w[a.md b.md])
    end

    # An undated page counts as the epoch. A later stand-in date would put b.md first.
    it "breaks an epoch tie by path when the dated document has the earlier path" do
      dated = instance_double(Jekyll::Document, relative_path: "a.md", date: Time.at(0))
      undated = instance_double(Jekyll::Page, relative_path: "b.md")

      expect(scoped_paths([undated, dated])).to eq(%w[a.md b.md])
    end

    it "sorts a later Time ahead of an earlier Date" do
      older = instance_double(Jekyll::Document, relative_path: "older.md", date: Date.new(2020, 1, 1))
      newer = instance_double(Jekyll::Document, relative_path: "newer.md", date: Time.new(2020, 1, 2))

      expect(scoped_paths([older, newer])).to eq(%w[newer.md older.md])
    end

    it "sorts a Date and an equal Time by relative path" do
      date = Date.new(2020, 1, 1)
      earlier_path = instance_double(Jekyll::Document, relative_path: "a.md", date: date)
      later_path = instance_double(Jekyll::Document, relative_path: "b.md", date: date.to_time)

      expect(scoped_paths([later_path, earlier_path])).to eq(%w[a.md b.md])
    end

    # Falls back to epoch ordering when a page subclass returns a truthy date that does not respond to to_time.
    it "falls back to epoch when a page subclass date does not respond to to_time" do
      site = build_site({})
      page = generated_page(site, name: "a.md") { def date = "2020-01-05" }
      dated = instance_double(Jekyll::Document, relative_path: "b.md", date: Time.new(2020, 1, 2))

      expect(scoped_paths([page, dated])).to eq(%w[b.md a.md])
    end

    it "orders entries newest date first, then by relative path" do
      site = build_site(
        "_posts/2020-01-03-beta.md" => page_body(title: "Beta"),
        "_posts/2020-01-03-alpha.md" => page_body(title: "Alpha"),
        "_posts/2020-01-04-later.md" => page_body(title: "Later")
      )
      root = scope_at(scopes_for(site), "/")

      expect(root.entries.map { |entry| entry.page.relative_path }).to eq(
        [
          "_posts/2020-01-04-later.md",
          "_posts/2020-01-03-alpha.md",
          "_posts/2020-01-03-beta.md"
        ]
      )
    end

    it "adds no category scope when categories are off" do
      site = build_site(
        "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [record]")
      )

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/"])
    end

    it "builds category scopes when a page has a nil categories key" do
      site = build_site(
        {
          "about.md" => page_body(title: "About", extra: "categories:"),
          "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [record]")
        },
        "llm_sidecars" => { "create_category_scopes" => true }
      )
      scopes = scopes_for(site)
      record = scope_at(scopes, "/category/record/")

      expect(record.entries.map { |entry| entry.page.data["title"] }).to eq(["Hello"])
      expect(scopes.map(&:path_prefix)).to eq(["/", "/category/record/"])
    end

    it "adds no category scope when the only categories value is nil" do
      site = build_site(
        { "about.md" => page_body(title: "About", extra: "categories:") },
        "llm_sidecars" => { "create_category_scopes" => true }
      )

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/"])
    end

    it "adds one category scope per non-empty category" do
      site = build_site(
        {
          "about.md" => page_body(title: "About"),
          "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: "categories: [record]"),
          "_posts/2020-01-03-other.md" => page_body(title: "Other", extra: "categories: [record, news]")
        },
        "llm_sidecars" => { "create_category_scopes" => true }
      )
      scopes = scopes_for(site)
      record = scope_at(scopes, "/category/record/")

      expect(record.title).to eq("record")
      expect(record.description).to eq("Category: record")
      expect(record.entries.map { |entry| entry.page.data["title"] }.sort).to eq(%w[Hello Other])
      expect(scope_at(scopes, "/category/news/").entries.map { |entry| entry.page.data["title"] }).to eq(["Other"])
      expect(scopes.map(&:path_prefix)).to eq(["/", "/category/news/", "/category/record/"])
    end

    it "uses the jekyll-archives category permalink and slug mode" do
      site = build_site(
        { "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: 'categories: ["Hello World_X"]') },
        "llm_sidecars" => { "create_category_scopes" => true },
        "jekyll-archives" => {
          "permalinks" => { "category" => "/archive/:name/" },
          "slug_mode" => "raw"
        }
      )

      expect(scope_at(scopes_for(site), "/archive/hello-world_x/")).not_to be_nil
    end

    it "uses /category/:name/ when archives does not set a permalink" do
      site = build_site(
        { "_posts/2020-01-02-hello.md" => page_body(title: "Hello", extra: 'categories: ["Hello World"]') },
        "llm_sidecars" => { "create_category_scopes" => true }
      )

      expect(scope_at(scopes_for(site), "/category/hello-world/").title).to eq("Hello World")
    end

    it "skips a category whose documents were all filtered out" do
      hidden = page_body(title: "Hidden", extra: "create_llm_sidecars: false\ncategories: [secret]")
      site = build_site(
        { "_posts/2020-01-02-hidden.md" => hidden },
        "llm_sidecars" => { "create_category_scopes" => true }
      )

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/"])
    end

    # Builds category scopes from stored item.data["categories"] rather than subclass Liquid attributes.
    it "reads categories from stored data rather than Liquid attributes" do
      site = build_site({}, "llm_sidecars" => { "create_category_scopes" => true })
      page = generated_page(
        site,
        data: { "title" => "Generated", "categories" => ["stored-category"] },
        liquid_attributes: ["categories"]
      ) { def categories = ["liquid-category"] }
      site.pages << page

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/", "/category/stored-category/"])
    end

    it "adds no collection scope when collections are off" do
      site = build_site(
        { "_garden/note.md" => page_body(title: "Note") },
        "collections" => { "garden" => { "output" => true } },
        "llm_sidecars" => { "included_collections" => %w[posts garden] }
      )

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/"])
    end

    it "adds a scope for each included writeable collection" do
      site = build_site(
        {
          "_garden/note.md" => page_body(title: "Note"),
          "about.md" => page_body(title: "About"),
          "_posts/2020-01-02-hello.md" => page_body(title: "Hello")
        },
        "collections" => { "garden" => { "output" => true } },
        "llm_sidecars" => { "create_collection_scopes" => true, "included_collections" => %w[posts garden] }
      )
      garden = scope_at(scopes_for(site), "/garden/")

      expect(garden.title).to eq("garden")
      expect(garden.description).to eq("Collection: garden")
      expect(garden.entries.map { |entry| entry.page.relative_path }).to eq(["_garden/note.md"])
      expect(scopes_for(site).map(&:path_prefix)).to eq(["/", "/garden/"])
    end

    it "skips a collection that is not writeable" do
      site = build_site(
        { "_garden/note.md" => page_body(title: "Note") },
        "collections" => { "garden" => { "output" => false } },
        "llm_sidecars" => { "create_collection_scopes" => true, "included_collections" => %w[posts garden] }
      )

      expect(scopes_for(site).map(&:path_prefix)).not_to include("/garden/")
    end

    it "skips an unwritable collection even when the caller supplies its entries" do
      site = build_site(
        { "_garden/note.md" => page_body(title: "Note") },
        "collections" => { "garden" => { "output" => false } },
        "llm_sidecars" => { "create_collection_scopes" => true, "included_collections" => %w[posts garden] }
      )
      document = site.collections["garden"].docs.first
      entry = JekyllLlmSidecars::Entry.new(
        page: document,
        summary_computer: ->(item) { JekyllLlmSidecars::Summary.line(item) },
        body_computer: ->(item) { JekyllLlmSidecars::Body.call(item) },
        preamble_computer: ->(entry) { JekyllLlmSidecars::Preamble.call(entry) }
      )
      scopes = described_class.call(site, JekyllLlmSidecars::Configuration.new(site), [entry])

      expect(scopes.map(&:path_prefix)).not_to include("/garden/")
    end

    it "keeps a later collection when an earlier name is missing or empty" do
      site = build_site(
        { "_garden/note.md" => page_body(title: "Note") },
        "collections" => {
          "drafts" => { "output" => true },
          "garden" => { "output" => true }
        },
        "llm_sidecars" => {
          "create_collection_scopes" => true,
          "included_collections" => %w[posts missing drafts garden]
        }
      )

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/", "/garden/"])
    end

    it "skips an empty collection" do
      site = build_site(
        { "about.md" => page_body(title: "About") },
        "collections" => { "garden" => { "output" => true } },
        "llm_sidecars" => { "create_collection_scopes" => true, "included_collections" => %w[posts garden] }
      )

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/"])
    end

    it "holds the census Entry in category, collection, and registered scopes" do
      site = build_site(
        { "_garden/note.md" => page_body(title: "Note", extra: "categories: [record]") },
        "collections" => { "garden" => { "output" => true } },
        "llm_sidecars" => {
          "create_category_scopes" => true,
          "create_collection_scopes" => true,
          "included_collections" => %w[garden]
        }
      )
      census = entries_for(site)
      JekyllLlmSidecars.register_scope_builder do |_site, _configuration, entries|
        [JekyllLlmSidecars::Scope.new(path_prefix: "/tags/record/", title: "", description: nil, entries: entries)]
      end
      scopes = described_class.call(site, JekyllLlmSidecars::Configuration.new(site), census)
      held = %w[/category/record/ /garden/ /tags/record/].map { |prefix| scope_at(scopes, prefix).entries }

      expect(census.size).to eq(1)
      expect(held).to all(contain_exactly(equal(census.first)))
    end

    it "passes the site, configuration, and census array to a registered builder" do
      site = build_site("about.md" => page_body(title: "About"))
      census = entries_for(site)
      configuration = JekyllLlmSidecars::Configuration.new(site)
      seen = nil
      JekyllLlmSidecars.register_scope_builder do |received_site, received_configuration, received_entries|
        seen = [received_site, received_configuration, received_entries]
        []
      end

      described_class.call(site, configuration, census)

      expect(seen[0]).to equal(site)
      expect(seen[1]).to equal(configuration)
      expect(seen[2]).to equal(census)
    end

    it "reuses the census entry when a builder constructs one for the same document" do
      site = build_site("about.md" => page_body(title: "About"))
      census = entries_for(site)
      constructed = nil
      JekyllLlmSidecars.register_scope_builder do |_site, _configuration, entries|
        constructed = JekyllLlmSidecars::Entry.new(
          page: entries.first.page,
          summary_computer: ->(_) { "other" },
          body_computer: ->(_) { "other" },
          preamble_computer: ->(_) { "other" }
        )
        []
      end

      described_class.call(site, JekyllLlmSidecars::Configuration.new(site), census)

      expect(constructed).to equal(census.first)
      expect(constructed.summary).to eq(census.first.summary)
    end

    it "adds no scope when a registered builder returns an empty scope" do
      site = build_site("about.md" => page_body(title: "About"))
      JekyllLlmSidecars.register_scope_builder do |_site, _configuration, _entries|
        JekyllLlmSidecars::Scope.new(path_prefix: "/empty/", title: "Empty", description: nil, entries: [])
      end

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/"])
    end

    it "adds no scope when a registered builder returns nil" do
      site = build_site("about.md" => page_body(title: "About"))
      JekyllLlmSidecars.register_scope_builder { nil }

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/"])
    end

    it "ignores a nil inside the array a registered builder returns" do
      site = build_site("about.md" => page_body(title: "About"))
      JekyllLlmSidecars.register_scope_builder { [nil] }

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/"])
    end

    it "adds no scope when a registered builder returns an empty array" do
      site = build_site("about.md" => page_body(title: "About"))
      JekyllLlmSidecars.register_scope_builder { |_site, _configuration, _entries| [] }

      expect(scopes_for(site).map(&:path_prefix)).to eq(["/"])
    end
  end
end
