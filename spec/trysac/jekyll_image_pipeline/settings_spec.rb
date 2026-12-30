# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllImagePipeline::Settings do
  it "has the documented defaults" do
    expect(described_class.from(nil)).to have_attributes(
      widths: [320, 640], sizes: nil, formats: ["webp"], quality: 82,
      processor: "mini_magick", output_dir: "assets/image-pipeline"
    )
  end

  it "takes the values of the section" do
    settings = described_class.from("widths" => [200], "formats" => [], "output_dir" => "/img/made/")

    expect(settings).to have_attributes(widths: [200], formats: [], output_dir: "img/made")
  end

  {
    { "width" => 320 } => /\Aimage_pipeline: unknown key width; the keys are widths, /,
    { "widths" => [] } => /widths must be whole numbers above 0/,
    { "widths" => [320, 0] } => /widths must be whole numbers above 0/,
    { "widths" => ["wide"] } => /widths must be whole numbers above 0/,
    { "formats" => ["bmp"] } => /formats must be a list of avif, webp/,
    { "quality" => 101 } => /quality must be a whole number from 1 to 100/,
    { "output_dir" => "../out" } => /output_dir must be a folder inside the site/,
    { "output_dir" => "" } => /output_dir must be a folder inside the site/,
    ["widths"] => /expected keys and values/
  }.each do |section, message|
    it "refuses #{section}" do
      expect { described_class.from(section) }
        .to raise_error(Trysac::JekyllImagePipeline::InvalidArgumentError, message)
    end
  end
end
