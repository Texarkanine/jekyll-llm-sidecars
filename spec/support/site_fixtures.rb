# frozen_string_literal: true

require "fileutils"
require "yaml"

module SiteFixtures
  def build_site(files, config = {})
    source = File.join(@temp_dir, "src")
    destination = File.join(@temp_dir, "_site")
    FileUtils.mkdir_p(source)
    File.write(File.join(source, "_config.yml"), YAML.dump(config))
    files.each do |relative, body|
      full = File.join(source, relative)
      FileUtils.mkdir_p(File.dirname(full))
      File.write(full, body)
    end

    site = Jekyll::Site.new(
      Jekyll.configuration(
        "source" => source,
        "destination" => destination,
        "quiet" => true
      )
    )
    site.read
    site
  end

  def process_site(files, config = {})
    site = build_site(files, config)
    site.process
    site
  end

  def read_dest(site, path)
    File.read(File.join(site.dest, path.delete_prefix("/")))
  end

  def page_body(title: nil, extra: nil, body: "Body")
    front = []
    front << "title: #{title}" if title
    front << extra if extra
    <<~MARKDOWN
      ---
      #{front.join("\n")}
      ---
      #{body}
    MARKDOWN
  end

  # Registers a Jekyll hook while the block runs. Jekyll has no public way to
  # remove a hook, so only this helper touches its private registry.
  def with_jekyll_hook(owner, event, hook)
    Jekyll::Hooks.register(owner, event, &hook)
    yield
  ensure
    Jekyll::Hooks.instance_variable_get(:@registry)[owner][event].delete(hook)
  end

  def generated_page(site, name: "generated.md", data: {}, liquid_attributes: [], &block)
    subclass = Class.new(Jekyll::PageWithoutAFile)
    unless liquid_attributes.empty?
      subclass.const_set(
        :ATTRIBUTES_FOR_LIQUID,
        (Jekyll::Page::ATTRIBUTES_FOR_LIQUID + liquid_attributes).freeze
      )
    end
    subclass.class_eval(&block) if block
    page = subclass.new(site, site.source, "", name)
    page.data.merge!(data)
    page
  end
end

RSpec.configure do |config|
  config.include SiteFixtures
end
