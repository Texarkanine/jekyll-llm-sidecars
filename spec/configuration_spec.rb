# frozen_string_literal: true

require "spec_helper"

RSpec.describe JekyllLlmSidecars::Configuration do
  subject(:configuration) { described_class.new(site) }

  let(:site_config) { {} }
  let(:site) { instance_double(Jekyll::Site, config: site_config) }

  def warnings_for
    warnings = []
    allow(Jekyll.logger).to receive(:warn) { |*args| warnings << args }
    yield
    warnings
  end

  describe "#initialize" do
    it "warns once about one unknown option" do
      site_config["llm_sidecars"] = { "include_page" => true }

      warnings = warnings_for { configuration }

      expect(warnings).to eq(
        [["Jekyll LLM Sidecars:", 'Unknown llm_sidecars option "include_page"; it will be ignored']]
      )
    end

    it "warns about each unknown option" do
      site_config["llm_sidecars"] = { "include_page" => true, "exclude_glob" => [] }

      warnings = warnings_for { configuration }

      expect(warnings).to eq(
        [
          ["Jekyll LLM Sidecars:", 'Unknown llm_sidecars option "include_page"; it will be ignored'],
          ["Jekyll LLM Sidecars:", 'Unknown llm_sidecars option "exclude_glob"; it will be ignored']
        ]
      )
    end

    it "warns once when llm_sidecars is not a mapping" do
      site_config["llm_sidecars"] = true

      warnings = warnings_for { configuration }

      expect(warnings).to eq(
        [["Jekyll LLM Sidecars:", "llm_sidecars should be a mapping of options, got TrueClass; ignoring it"]]
      )
    end

    it "does not warn when llm_sidecars is missing" do
      expect(warnings_for { configuration }).to eq([])
    end

    it "does not warn about any known option with a valid value kind" do
      site_config["llm_sidecars"] = {
        "create_sidecars" => true, "create_llms_txt" => true,
        "create_llms_full_txt" => false, "create_category_scopes" => true,
        "create_collection_scopes" => true, "include_pages" => false,
        "included_collections" => %w[posts], "excluded_globs" => []
      }

      expect(warnings_for { configuration }).to eq([])
    end

    it "warns about an unknown option that follows a known option" do
      site_config["llm_sidecars"] = { "create_sidecars" => true, "include_page" => true }

      warnings = warnings_for { configuration }

      expect(warnings).to eq(
        [["Jekyll LLM Sidecars:", 'Unknown llm_sidecars option "include_page"; it will be ignored']]
      )
    end

    it "accepts a hash subclass without a non-mapping warning" do
      block = Class.new(Hash).new
      block["create_sidecars"] = false
      site_config["llm_sidecars"] = block

      warnings = warnings_for { configuration }

      expect(warnings).to eq([])
      expect(configuration.create_sidecars?).to be false
    end

    it "warns with the replacement key for each removed config key without an unknown-option warning" do
      site_config["llm_sidecars"] = {
        "create_markdown" => false, "create_llms_full" => true,
        "include_categories" => true, "include_collections" => true,
        "include_paths" => %w[garden], "exclude_paths" => []
      }
      expected = [
        'Option "create_markdown" was removed; use create_sidecars instead',
        'Option "create_llms_full" was removed; use create_llms_full_txt instead',
        'Option "include_categories" was removed; use create_category_scopes instead',
        'Option "include_collections" was removed; use create_collection_scopes instead',
        'Option "include_paths" was removed; use include_pages and included_collections instead',
        'Option "exclude_paths" was removed; use excluded_globs instead'
      ].map { |message| ["Jekyll LLM Sidecars:", message] }

      expect(warnings_for { configuration }).to eq(expected)
    end

    it "warns once when a boolean option is not a boolean" do
      site_config["llm_sidecars"] = { "create_llms_txt" => true, "create_sidecars" => "false" }

      warnings = warnings_for { configuration }

      expect(warnings).to eq(
        [["Jekyll LLM Sidecars:", 'Option "create_sidecars" should be a boolean, got String; using default']]
      )
    end

    it "warns once when a boolean option is explicitly nil" do
      site_config["llm_sidecars"] = { "include_pages" => nil }

      warnings = warnings_for { configuration }

      expect(warnings).to eq(
        [["Jekyll LLM Sidecars:", 'Option "include_pages" should be a boolean, got NilClass; using default']]
      )
    end

    it "warns once when a list option is not an array" do
      site_config["llm_sidecars"] = { "excluded_globs" => [], "included_collections" => "garden" }

      warnings = warnings_for { configuration }

      expect(warnings).to eq(
        [["Jekyll LLM Sidecars:", 'Option "included_collections" should be a list, got String; using default']]
      )
    end

    it "warns once when a list option is explicitly nil" do
      site_config["llm_sidecars"] = { "excluded_globs" => nil }

      warnings = warnings_for { configuration }

      expect(warnings).to eq(
        [["Jekyll LLM Sidecars:", 'Option "excluded_globs" should be a list, got NilClass; using default']]
      )
    end

    it "accepts an array subclass for a list option without warning" do
      list = Class.new(Array).new(["garden"])
      site_config["llm_sidecars"] = { "included_collections" => list }

      warnings = warnings_for { configuration }

      expect(warnings).to eq([])
      expect(configuration.included_collections).to eq(["garden"])
    end
  end

  describe "#create_sidecars?" do
    it "defaults to true when llm_sidecars is absent" do
      expect(configuration.create_sidecars?).to be true
    end

    it "ignores settings under a top-level llms_txt block" do
      site_config["llms_txt"] = { "create_sidecars" => false }

      expect(configuration.create_sidecars?).to be true
    end

    it "stays true when only the removed create_markdown key sets it false" do
      site_config["llm_sidecars"] = { "create_markdown" => false }

      expect(configuration.create_sidecars?).to be true
    end

    it "is false when the block sets it false" do
      site_config["llm_sidecars"] = { "create_sidecars" => false }

      expect(configuration.create_sidecars?).to be false
    end

    it "reads flags from a hash subclass" do
      block = Class.new(Hash).new
      block["create_sidecars"] = false
      site_config["llm_sidecars"] = block

      expect(configuration.create_sidecars?).to be false
    end

    it "stays true when llm_sidecars is not a hash" do
      site_config["llm_sidecars"] = "nope"

      expect(configuration.create_sidecars?).to be true
    end

    it "falls back to true when given a non-boolean value" do
      site_config["llm_sidecars"] = { "create_sidecars" => "false" }

      expect(configuration.create_sidecars?).to be true
    end
  end

  describe "#create_llms_txt?" do
    it "defaults to true when llm_sidecars is absent" do
      expect(configuration.create_llms_txt?).to be true
    end

    it "is false when the block sets it false" do
      site_config["llm_sidecars"] = { "create_llms_txt" => false }

      expect(configuration.create_llms_txt?).to be false
    end

    it "falls back to true when given a non-boolean value" do
      site_config["llm_sidecars"] = { "create_llms_txt" => 0 }

      expect(configuration.create_llms_txt?).to be true
    end
  end

  describe "#create_llms_full_txt?" do
    it "defaults to false when llm_sidecars is absent" do
      expect(configuration.create_llms_full_txt?).to be false
    end

    it "stays false when only the removed create_llms_full key sets it true" do
      site_config["llm_sidecars"] = { "create_llms_full" => true }

      expect(configuration.create_llms_full_txt?).to be false
    end

    it "is true when the block sets it true" do
      site_config["llm_sidecars"] = { "create_llms_full_txt" => true }

      expect(configuration.create_llms_full_txt?).to be true
    end

    it "falls back to false when given a non-boolean value" do
      site_config["llm_sidecars"] = { "create_llms_full_txt" => "true" }

      expect(configuration.create_llms_full_txt?).to be false
    end
  end

  describe "#create_category_scopes?" do
    it "defaults to false when llm_sidecars is absent" do
      expect(configuration.create_category_scopes?).to be false
    end

    it "stays false when only the removed include_categories key sets it true" do
      site_config["llm_sidecars"] = { "include_categories" => true }

      expect(configuration.create_category_scopes?).to be false
    end

    it "is true when the block sets it true" do
      site_config["llm_sidecars"] = { "create_category_scopes" => true }

      expect(configuration.create_category_scopes?).to be true
    end

    it "falls back to false when given a non-boolean value" do
      site_config["llm_sidecars"] = { "create_category_scopes" => %w[news] }

      expect(configuration.create_category_scopes?).to be false
    end
  end

  describe "#create_collection_scopes?" do
    it "defaults to false when llm_sidecars is absent" do
      expect(configuration.create_collection_scopes?).to be false
    end

    it "stays false when only the removed include_collections key sets it true" do
      site_config["llm_sidecars"] = { "include_collections" => true }

      expect(configuration.create_collection_scopes?).to be false
    end

    it "is true when the block sets it true" do
      site_config["llm_sidecars"] = { "create_collection_scopes" => true }

      expect(configuration.create_collection_scopes?).to be true
    end

    it "falls back to false when given a non-boolean value" do
      site_config["llm_sidecars"] = { "create_collection_scopes" => %w[garden] }

      expect(configuration.create_collection_scopes?).to be false
    end
  end

  describe "#include_pages?" do
    it "defaults to true when llm_sidecars is absent" do
      expect(configuration.include_pages?).to be true
    end

    it "is false when the block sets it false" do
      site_config["llm_sidecars"] = { "include_pages" => false }

      expect(configuration.include_pages?).to be false
    end

    it "falls back to true when given a non-boolean value" do
      site_config["llm_sidecars"] = { "include_pages" => "no" }

      expect(configuration.include_pages?).to be true
    end
  end

  describe "#included_collections" do
    it "defaults to posts when llm_sidecars is absent" do
      expect(configuration.included_collections).to eq(%w[posts])
    end

    it "stays posts when only the removed include_paths key sets a list" do
      site_config["llm_sidecars"] = { "include_paths" => %w[garden] }

      expect(configuration.included_collections).to eq(%w[posts])
    end

    it "replaces the default when the block sets a list" do
      site_config["llm_sidecars"] = { "included_collections" => ["garden"] }

      expect(configuration.included_collections).to eq(["garden"])
    end

    it "replaces the default with an empty list when the block sets one" do
      site_config["llm_sidecars"] = { "included_collections" => [] }

      expect(configuration.included_collections).to eq([])
    end

    it "keeps a repeated label only once" do
      site_config["llm_sidecars"] = { "included_collections" => %w[posts garden garden] }

      expect(configuration.included_collections).to eq(%w[posts garden])
    end

    it "keeps first-seen order for non-adjacent repeats" do
      site_config["llm_sidecars"] = { "included_collections" => %w[posts docs posts garden docs] }

      expect(configuration.included_collections).to eq(%w[posts docs garden])
    end

    it "accepts an array subclass" do
      list = Class.new(Array).new(["garden"])
      site_config["llm_sidecars"] = { "included_collections" => list }

      expect(configuration.included_collections).to eq(["garden"])
    end

    it "falls back to the default when given a non-list value" do
      site_config["llm_sidecars"] = { "included_collections" => "garden" }

      expect(configuration.included_collections).to eq(%w[posts])
    end
  end

  describe "#excluded_globs" do
    let(:default_excluded) { ["/README.md", "/CHANGELOG.md", "/404.html", "/assets/**/*"] }

    it "defaults to the README sample when llm_sidecars is absent" do
      expect(configuration.excluded_globs).to eq(default_excluded)
    end

    it "keeps that default when the block sets other keys only" do
      site_config["llm_sidecars"] = { "create_sidecars" => false }

      expect(configuration.excluded_globs).to eq(default_excluded)
    end

    it "keeps that default when only the removed exclude_paths key sets a list" do
      site_config["llm_sidecars"] = { "exclude_paths" => ["/secret/**"] }

      expect(configuration.excluded_globs).to eq(default_excluded)
    end

    it "replaces the default when the block sets a list" do
      site_config["llm_sidecars"] = { "excluded_globs" => ["/secret/**"] }

      expect(configuration.excluded_globs).to eq(["/secret/**"])
    end

    it "replaces the default with an empty list when the block sets one" do
      site_config["llm_sidecars"] = { "excluded_globs" => [] }

      expect(configuration.excluded_globs).to eq([])
    end

    it "falls back to the default when given a non-list value" do
      site_config["llm_sidecars"] = { "excluded_globs" => "/secret/**" }

      expect(configuration.excluded_globs).to eq(default_excluded)
    end
  end
end
