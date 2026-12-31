# frozen_string_literal: true

require "spec_helper"

Jekyll::Hooks.register(:site, :post_read) do |site|
  next unless site.config["llms_bracket_false"]

  subclass = Class.new(Jekyll::Page) do
    def [](property)
      return false if property == "llms"

      super
    end
  end
  site.pages.map! do |page|
    next page unless page.name == "about.md"

    source_dir = File.dirname(page.relative_path)
    source_dir = "" if source_dir == "."
    subclass.new(site, site.source, source_dir, page.name)
  end
end

RSpec.describe JekyllLlmSidecars::Census do
  describe ".call" do
    def relative_paths(entries)
      entries.map { |entry| entry.item.relative_path }.sort
    end

    def census_for(site)
      described_class.call(site, JekyllLlmSidecars::Configuration.new(site))
    end

    def warnings_for
      warnings = []
      allow(Jekyll.logger).to receive(:warn) { |*args| warnings << args }
      yield
      warnings
    end

    def deprecation_lines
      Jekyll.logger.log_level = :warn
      Jekyll.logger.messages.clear
      yield
      Jekyll.logger.messages.grep(/to_ary/)
    ensure
      Jekyll.logger.log_level = :error
    end

    let(:base_files) do
      {
        "about.md" => page_body(title: "About"),
        "README.md" => page_body(title: "Read me"),
        "CHANGELOG.md" => page_body(title: "Changes"),
        "404.html" => "<h1>Missing</h1>",
        "assets/pic.md" => page_body(title: "Pic"),
        "assets/nested/note.md" => page_body(title: "Nested"),
        "_posts/2020-01-02-hello.md" => page_body(title: "Hello"),
        "_garden/note.md" => page_body(title: "Note")
      }
    end

    it "includes pages and posts and skips other collections by default" do
      site = build_site(base_files, "collections" => { "garden" => { "output" => true } })

      expect(relative_paths(census_for(site))).to eq(["_posts/2020-01-02-hello.md", "about.md"])
    end

    it "includes each document once when a label is repeated" do
      site = build_site(
        base_files,
        "llm_sidecars" => { "include_paths" => %w[pages posts posts] }
      )

      paths = relative_paths(census_for(site))

      expect(paths).to eq(paths.uniq)
      expect(paths).to include("_posts/2020-01-02-hello.md")
    end

    it "warns once about a repeated unknown include label" do
      site = build_site(
        base_files,
        "llm_sidecars" => { "include_paths" => %w[pages post post] }
      )

      warnings = warnings_for { census_for(site) }

      expect(warnings).to eq(
        [["Jekyll LLM Sidecars:", 'Unknown include_paths label "post"; no such collection, it will be ignored']]
      )
    end

    it "does not warn about pages and real collections" do
      site = build_site(
        base_files,
        "llm_sidecars" => { "include_paths" => %w[pages posts] }
      )

      expect(warnings_for { census_for(site) }).to eq([])
    end

    it "skips an include name that is not a collection" do
      site = build_site(
        base_files,
        "llm_sidecars" => { "include_paths" => %w[pages posts missing] }
      )

      expect(relative_paths(census_for(site))).to eq(["_posts/2020-01-02-hello.md", "about.md"])
    end

    it "includes a collection only when that collection is listed" do
      site = build_site(
        base_files,
        "collections" => { "garden" => { "output" => true } },
        "llm_sidecars" => { "include_paths" => %w[pages posts garden] }
      )

      expect(relative_paths(census_for(site))).to include("_garden/note.md")
    end

    it "skips documents whose write? is false" do
      site = build_site(
        base_files.merge("_notes/secret.md" => page_body(title: "Private note", body: "Not meant to be published.")),
        "collections" => {
          "garden" => { "output" => true },
          "notes" => { "output" => false }
        },
        "llm_sidecars" => { "include_paths" => %w[pages posts garden notes] }
      )
      secret = site.collections["notes"].docs.find { |doc| doc.relative_path == "_notes/secret.md" }

      expect(secret.write?).to be false
      expect(relative_paths(census_for(site))).to eq(
        ["_garden/note.md", "_posts/2020-01-02-hello.md", "about.md"]
      )
    end

    it "warns once and names a listed collection that Jekyll does not write" do
      allow(Jekyll.logger).to receive(:warn).and_call_original
      expect(Jekyll.logger).to receive(:warn).with(
        "Jekyll LLM Sidecars:",
        a_string_including("notes")
      ).once.and_call_original

      site = build_site(
        base_files.merge("_notes/secret.md" => page_body(title: "Private note")),
        "collections" => { "notes" => { "output" => false } },
        "llm_sidecars" => { "include_paths" => %w[pages posts notes notes] }
      )

      census_for(site)
    end

    it "does not warn when a listed collection is writeable" do
      allow(Jekyll.logger).to receive(:warn).and_call_original
      expect(Jekyll.logger).not_to receive(:warn)

      site = build_site(
        base_files,
        "collections" => { "garden" => { "output" => true } },
        "llm_sidecars" => { "include_paths" => %w[pages posts garden] }
      )

      expect(relative_paths(census_for(site))).to include("_garden/note.md", "about.md")
    end

    it "reads an included collection from that collection's documents" do
      site = build_site(
        base_files,
        "collections" => { "garden" => { "output" => true } },
        "llm_sidecars" => { "include_paths" => %w[garden] }
      )
      entries = nil
      lines = deprecation_lines { entries = census_for(site) }

      expect(relative_paths(entries)).to eq(site.collections["garden"].docs.map(&:relative_path))
      expect(lines).to eq([])
    end

    it "selects nothing and records no to_ary warning when an include name is missing" do
      site = build_site(base_files, "llm_sidecars" => { "include_paths" => %w[missing] })
      entries = nil
      lines = deprecation_lines { entries = census_for(site) }

      expect(entries).to eq([])
      expect(lines).to eq([])
    end

    it "records no to_ary warning for a default site" do
      site = build_site(base_files)
      lines = deprecation_lines { census_for(site) }

      expect(lines).to eq([])
    end

    it "keeps a page when front matter omits llms and the page reader returns false" do
      site = build_site(
        { "about.md" => page_body(title: "About") },
        "llms_bracket_false" => true
      )

      expect(relative_paths(census_for(site))).to include("about.md")
    end

    it "drops a document whose front matter sets llms false" do
      files = base_files.merge(
        "_posts/2020-01-03-hidden.md" => page_body(title: "Hidden", extra: "llms: false")
      )
      site = build_site(files)

      expect(relative_paths(census_for(site))).not_to include("_posts/2020-01-03-hidden.md")
      expect(relative_paths(census_for(site))).to include("_posts/2020-01-02-hello.md")
    end

    it "drops a document when a glob matches its URL" do
      site = build_site("about.md" => page_body(title: "About"), "keep.md" => page_body(title: "Keep"))
      about = site.pages.find { |page| page.name == "about.md" }
      site.config["llm_sidecars"] = { "exclude_paths" => [about.url] }

      paths = relative_paths(census_for(site))

      expect(paths).not_to include("about.md")
      expect(paths).to include("keep.md")
    end

    it "drops a document when a glob matches its markdown path" do
      site = build_site("about.md" => page_body(title: "About"), "keep.md" => page_body(title: "Keep"))
      site.config["llm_sidecars"] = { "exclude_paths" => ["/about.md"] }

      expect(relative_paths(census_for(site))).to eq(["keep.md"])
    end

    it "drops a document when a glob matches its source path" do
      site = build_site("about.md" => page_body(title: "About"), "keep.md" => page_body(title: "Keep"))
      about = site.pages.find { |page| page.name == "about.md" }
      site.config["llm_sidecars"] = { "exclude_paths" => [about.path] }

      expect(relative_paths(census_for(site))).to eq(["keep.md"])
    end

    it "drops a directory index when the glob ends in a double star" do
      site = build_site(
        "tags/index.md" => page_body(title: "Tags", extra: "permalink: /tags/index.html"),
        "keep.md" => page_body(title: "Keep")
      )
      site.config["llm_sidecars"] = { "exclude_paths" => ["/tags/**/*"] }

      expect(relative_paths(census_for(site))).to eq(["keep.md"])
    end

    it "drops a one-segment path when the glob ends in a double star" do
      site = build_site(
        "error/404.md" => page_body(title: "Missing", extra: "permalink: /error/404.html"),
        "keep.md" => page_body(title: "Keep")
      )
      site.config["llm_sidecars"] = { "exclude_paths" => ["/error/**/*"] }

      expect(relative_paths(census_for(site))).to eq(["keep.md"])
    end

    it "builds one Entry per selected document and uses Summary.line" do
      site = build_site("about.md" => page_body(title: "About"))
      entries = census_for(site)

      expect(entries.size).to eq(1)
      expect(entries.first.summary).to eq(JekyllLlmSidecars::Summary.line(entries.first.item))
      expect(entries.first.body).to eq(entries.first.item.content)
      expect(entries.first.preamble).to eq("# About\n\n")
    end

    it "discards an entry registered before the census runs" do
      site = build_site("about.md" => page_body(title: "About"))
      page = site.pages.find { |candidate| candidate.relative_path == "about.md" }
      stale = JekyllLlmSidecars::Entry.new(
        item: page,
        summary_computer: ->(_) { "stale" },
        body_computer: ->(_) { "stale" },
        preamble_computer: ->(_) { "stale" }
      )

      entry = census_for(site).find { |candidate| candidate.item.equal?(page) }

      expect(entry).not_to equal(stale)
      expect(entry.summary).not_to eq("stale")
    end
  end
end
