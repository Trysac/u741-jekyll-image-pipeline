# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllImagePipeline::CopyProcessor do
  let(:page) { '{% image photo.jpg alt="" %}{% image photo.jpg alt="" widths="100,200" %}' }

  before { write("photo.jpg", fixture("photo.jpg")) }

  %w[copy missing].each do |name|
    it "writes only the original size and prints one warning with the processor #{name}" do
      html = build(page, "processor" => name)

      expect(html.scan(/photo-(\d+)-\h{8}\.jpg \1w/).flatten).to eq(%w[600 600])
      expect(warnings.size).to eq(1)
      expect(images.map { |file| File.binread(File.join(folder, "site/assets/image-pipeline", file)) })
        .to eq([fixture("photo.jpg")])
    end
  end

  it "says why it copies" do
    build(page, "processor" => "missing")

    expect(warnings.first).to include("the program of missing is not installed; images are copied")
  end

  it "prints nothing when no page has an image" do
    build("text", "processor" => "missing")

    expect(warnings).to be_empty
  end
end
