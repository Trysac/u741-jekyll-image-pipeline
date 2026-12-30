# frozen_string_literal: true

require "spec_helper"
require "yaml"

# Builds a site with the examples of the README, as they are written.
RSpec.describe "README" do
  readme = File.read(File.expand_path("../README.md", __dir__))
  blocks = readme.scan(/^```(\w+)\n(.*?)^```$/m).group_by(&:first).transform_values { |found| found.map(&:last) }

  define_method(:example) { |language, text| blocks.fetch(language).find { |block| block.include?(text) } }

  before do
    RecordingProcessor.formats = ["webp"]
    write("photo.png", png(1000, 500))
  end

  it "accepts the configuration, which has the default values" do
    section = YAML.safe_load(example("yaml", "image_pipeline")).fetch("image_pipeline")
    settings = Trysac::JekyllImagePipeline::Settings

    expect(settings.from(section)).to eq(settings.from(nil).with(sizes: section["sizes"]))
    expect(section.keys).to match_array(settings::DEFAULTS.keys)
  end

  it "writes the HTML of the first example" do
    expected = example("html", "<picture>").gsub(/\n\s*/, " ").gsub("> <", "><").strip

    expect(without_hash(build(example("liquid", "A cat").strip))).to eq(without_hash(expected))
  end

  blocks.fetch("liquid").each_with_index do |source, index|
    it "builds the Liquid example #{index + 1}" do
      expect(build(source).scan("<img ").size).to eq(source.scan("{% image").size)
    end
  end

  it "builds with the processor of the example" do
    Object.class_eval(example("ruby", "register_processor"), "README.md")
    build('{% image photo.png alt="" %}', "processor" => "logged")

    expect(images.size).to eq(1)
    expect(log.string).to match(/Image: .*photo-1000-\h{8}\.png/)
  end

  it "names the gem and the entry point as they are" do
    line = example("ruby", "git:")
    specification = Gem::Specification.load(File.expand_path("../library.gemspec", __dir__))

    expect(line).to include("gem \"#{specification.name}\"", "git: \"#{specification.homepage}\"")
    expect(specification.files).to include("lib/#{line[/require: "(.+?)"/, 1]}.rb")
  end
end
