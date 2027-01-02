# frozen_string_literal: true

require "open3"
require "spec_helper"

# Bundler loads the gemspec, which defines the module before any example
# runs. A fresh process is the only way to see what each require path loads.
RSpec.describe JekyllLlmSidecars do
  def child_require(script)
    lib = File.expand_path("../lib", __dir__)
    # An empty gem home matches CI, where Jekyll exists only inside the bundle.
    # Parent load path carries Jekyll and its dependencies. -I does not
    # evaluate the gemspec, so the constant is still undefined until require.
    load_args = [lib, *$LOAD_PATH].uniq.flat_map { |path| ["-I", path] }
    Bundler.with_unbundled_env do
      ENV["GEM_HOME"] = Dir.mktmpdir
      ENV["GEM_PATH"] = ""
      Open3.capture3(Gem.ruby, *load_args, "-e", script)
    end
  end

  describe "require \"jekyll-llm-sidecars\"" do
    it "defines JekyllLlmSidecars::VERSION and no nested Jekyll::LlmSidecars" do
      _stdout, stderr, status = child_require(
        "abort 'preloaded' if defined?(JekyllLlmSidecars); " \
        "require 'jekyll-llm-sidecars'; " \
        "abort 'nested' if defined?(Jekyll::LlmSidecars); " \
        "exit(Gem::Version.correct?(JekyllLlmSidecars::VERSION))"
      )
      expect(status).to be_success, stderr
    end
  end

  describe "require \"jekyll/llm_sidecars\"" do
    it "raises LoadError" do
      _stdout, stderr, status = child_require(
        "begin; require 'jekyll/llm_sidecars'; abort 'loaded'; " \
        "rescue LoadError => e; abort e.message unless e.path == 'jekyll/llm_sidecars'; end"
      )
      expect(status).to be_success, stderr
    end
  end
end
