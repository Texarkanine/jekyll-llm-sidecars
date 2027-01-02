# frozen_string_literal: true

require "fileutils"
require "json"
require "open3"
require "strscan"
require "spec_helper"

RSpec.describe JekyllLlmSidecars do
  describe "README demo examples" do
    let(:root_dir) { File.expand_path("..", __dir__) }
    let(:fixture_dir) { File.join(root_dir, "spec/fixtures/demo-site") }
    let(:readme_path) { File.join(root_dir, "README.md") }

    # Parses `<!-- demo-*: <path> -->` markers and their immediately following fenced blocks.
    def parse_readme_blocks(readme)
      scanner = StringScanner.new(readme)
      blocks = []
      while scanner.scan_until(/<!--\s*(demo-[^\n>]*?)\s*-->/)
        marker_body = scanner[1]
        match = marker_body.match(/\A(demo-(?:source|output-contains|output)):\s*(\S+)\z/)
        raise "Malformed README demo marker: <!-- #{marker_body} -->" unless match
        raise "README block `<!-- #{marker_body} -->` has no adjacent fenced code block" unless scanner.scan(
          /\r?\n```[^\n]*\r?\n(.*?)^```/m
        )

        blocks << {
          marker: "<!-- #{marker_body} -->", kind: match[1], target: match[2], content: scanner[1]
        }.freeze
      end
      raise "Expected README to contain marked demo blocks" if blocks.empty?

      blocks
    end

    # Copies spec/fixtures/demo-site into a temporary directory and builds it once with disk caching off.
    def build_demo_site
      src = File.join(@temp_dir, "demo-src")
      dest = File.join(@temp_dir, "demo-dest")
      FileUtils.cp_r(fixture_dir, src)
      site = Jekyll::Site.new(
        Jekyll.configuration("source" => src, "destination" => dest, "quiet" => true, "disable_disk_cache" => true)
      )
      site.process
      dest
    end

    # Compares one parsed README block against the fixture or built file and returns an error string or nil.
    def verify_demo_block(block, dest_dir)
      base = block[:kind] == "demo-source" ? fixture_dir : dest_dir
      file_path = File.join(base, block[:target])
      return "README block `#{block[:marker]}` references missing file #{file_path}" unless File.exist?(file_path)

      actual = File.read(file_path)
      if block[:kind] == "demo-output-contains"
        needle = block[:content].chomp
        tag_complete = !needle.start_with?("<") || needle.end_with?(">")
        return if !needle.empty? && tag_complete && actual.match?(/(?:\A|[\s>])#{Regexp.escape(needle)}(?=\s|<|\z)/)

        return "README block `#{block[:marker]}` snippet not found in #{file_path}:\nexpected:\n#{needle}"
      end
      return if actual == block[:content]

      "README block `#{block[:marker]}` differs from #{file_path}:\nexpected:\n#{block[:content]}\ngot:\n#{actual}"
    end

    # Builds a copy of the demo site in a fresh child Ruby process with sibling plugins loaded.
    def build_with_sibling_plugins(dest)
      src = File.join(@temp_dir, "plugin-src")
      FileUtils.cp_r(fixture_dir, src)
      script = <<~RUBY
        require "json"
        require "jekyll"
        require "jekyll-llm-sidecars"
        require "jekyll-sitemap"
        require "jekyll-feed"
        require "jekyll-redirect-from"
        config = Jekyll.configuration(
          "source" => ARGV[0], "destination" => ARGV[1], "quiet" => true, "disable_disk_cache" => true
        )
        site = Jekyll::Site.new(config)
        site.process
        puts JSON.generate(static_file_classes: site.static_files.map { |file| file.class.name })
      RUBY
      Open3.capture3(Gem.ruby, "-e", script, src, dest)
    end

    # Extracts the fenced Ruby block immediately after `<!-- readme-plugin: <name> -->`.
    def parse_readme_plugin(readme, name)
      pattern = /<!--\s*readme-plugin:\s*#{Regexp.escape(name)}\s*-->\r?\n```ruby\r?\n(.*?)^```/m
      match = readme.match(pattern)
      raise "README plugin marker `<!-- readme-plugin: #{name} -->` with adjacent Ruby block not found" unless match

      match[1]
    end

    # Runs a README plugin snippet in a child Ruby process against a tagged demo site copy.
    def build_with_readme_plugin(snippet, dest, config = {})
      src = File.join(@temp_dir, "custom-scope-src")
      FileUtils.cp_r(fixture_dir, src)
      tagged_post = File.join(src, "_posts/2024-05-01-hello-world.md")
      tagged = File.read(tagged_post).sub("categories: [meta]\n", "categories: [meta]\ntags: [foo, C++ Tips]\n")
      File.write(tagged_post, tagged)
      script = <<~RUBY
        require "json"
        require "jekyll"
        require "jekyll-llm-sidecars"
        #{snippet}
        config = Jekyll.configuration(
          JSON.parse(ARGV[2]).merge(
            "source" => ARGV[0], "destination" => ARGV[1], "quiet" => true, "disable_disk_cache" => true
          )
        )
        Jekyll::Site.new(config).process
      RUBY
      Open3.capture3(Gem.ruby, "-e", script, src, dest, JSON.generate(config))
    end

    it "matches every marked block in README.md against the demo site build" do
      blocks = parse_readme_blocks(File.read(readme_path))
      dest_dir = build_demo_site
      errors = blocks.filter_map { |block| verify_demo_block(block, dest_dir) }
      expect(errors).to be_empty, -> { errors.join("\n\n") }
      expect(Dir.glob("**/{.jekyll-cache,_site}", File::FNM_DOTMATCH, base: fixture_dir)).to be_empty
    end

    it "rejects README content with zero demo markers" do
      expect { parse_readme_blocks("# Title\n\nNo markers here.\n") }
        .to raise_error(RuntimeError, /Expected README to contain marked demo blocks/)
    end

    it "rejects unknown demo markers" do
      markdown = "<!-- demo-unknown: llms.txt -->\n```markdown\nhi\n```\n"
      expect { parse_readme_blocks(markdown) }
        .to raise_error(RuntimeError, /Malformed README demo marker: <!-- demo-unknown: llms\.txt -->/)
    end

    it "rejects a demo marker with a blank line before its fence" do
      markdown = "<!-- demo-output: llms.txt -->\n\n```markdown\nhi\n```\n"
      expect { parse_readme_blocks(markdown) }
        .to raise_error(RuntimeError, /<!-- demo-output: llms\.txt -->.*adjacent fenced code block/)
    end

    it "rejects a demo marker with no fenced code block" do
      markdown = "<!-- demo-output: llms.txt -->\nPlain text instead of a fence.\n"
      expect { parse_readme_blocks(markdown) }
        .to raise_error(RuntimeError, /<!-- demo-output: llms\.txt -->.*adjacent fenced code block/)
    end

    it "names the block and file when a marked block differs from the built output" do
      dest_dir = build_demo_site
      block = {
        marker: "<!-- demo-output: llms.txt -->",
        kind: "demo-output",
        target: "llms.txt",
        content: "# Wrong Title\n"
      }
      error = verify_demo_block(block, dest_dir)
      expect(error).to start_with("README block `#{block[:marker]}` differs from #{File.join(dest_dir, "llms.txt")}:")
    end

    it "rejects a truncated demo-output-contains tag and names the block and file" do
      dest_dir = build_demo_site
      block = {
        marker: "<!-- demo-output-contains: meta/2024/05/01/hello-world.html -->",
        kind: "demo-output-contains",
        target: "meta/2024/05/01/hello-world.html",
        content: '<link rel="alternate" type="text/markdown" href="https://example.com/meta/2024/05/01/hello-world.md"'
      }
      error = verify_demo_block(block, dest_dir)
      file_path = File.join(dest_dir, "meta/2024/05/01/hello-world.html")
      expect(error).to start_with("README block `#{block[:marker]}` snippet not found in #{file_path}:")
    end

    it "builds alongside jekyll-sitemap, jekyll-feed, and jekyll-redirect-from in isolation" do
      dest = File.join(@temp_dir, "plugin-dest")
      stdout, stderr, status = build_with_sibling_plugins(dest)
      expect(status).to be_success, stderr
      expect(JSON.parse(stdout).fetch("static_file_classes")).to all(eq("Jekyll::StaticFile"))

      expected_files = %w[
        sitemap.xml feed.xml llms.txt llms-full.txt
        meta/2024/05/01/hello-world.md meta/2024/06/01/second.md about.md
      ]
      expect(expected_files.select { |file| File.exist?(File.join(dest, file)) }).to eq(expected_files)
      expect(defined?(Jekyll::JekyllSitemap)).to be_nil
      expect(defined?(JekyllFeed::Generator)).to be_nil
      expect(defined?(JekyllRedirectFrom::Generator)).to be_nil
    end

    it "runs the README custom-scopes example against the current API" do
      snippet = parse_readme_plugin(File.read(readme_path), "custom-scopes")
      dest = File.join(@temp_dir, "custom-scope-dest")
      _stdout, stderr, status = build_with_readme_plugin(snippet, dest)

      expect(status).to be_success, stderr
      tag_llms_txt = File.read(File.join(dest, "tag/foo/llms.txt"))
      expect(tag_llms_txt).to include(
        "# foo", "> Tag: foo", "[Hello, World](https://example.com/meta/2024/05/01/hello-world.md)"
      )
    end

    it "puts the README custom-scopes files where jekyll-archives settings put tag pages" do
      snippet = parse_readme_plugin(File.read(readme_path), "custom-scopes")
      dest = File.join(@temp_dir, "custom-scope-dest")
      archives = { "permalinks" => { "tag" => "/t/:name/" }, "slug_mode" => "pretty" }
      _stdout, stderr, status = build_with_readme_plugin(snippet, dest, "jekyll-archives" => archives)

      expect(status).to be_success, stderr
      expect(Dir.glob("t/*/llms.txt", base: dest)).to contain_exactly("t/foo/llms.txt", "t/c++-tips/llms.txt")
    end
  end
end
