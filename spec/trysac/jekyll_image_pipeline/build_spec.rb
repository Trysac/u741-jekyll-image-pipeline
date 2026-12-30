# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllImagePipeline::Build do
  let(:page) { '{% image a.png alt="" %}{% image b.png alt="" %}' }

  before do
    write("a.png", png(1000, 500))
    write("b.png", png(800, 800))
  end

  def made = RecordingProcessor.conversions.map { |conversion| File.basename(conversion.source) }

  it "an unchanged second build converts nothing" do
    first = build(page)
    RecordingProcessor.reset

    expect(build(page)).to eq(first)
    expect(made.size).to eq(0)
    expect(images.size).to eq(4)
  end

  it "makes only the sizes of the image that changed, with another name" do
    build(page)
    before = images
    RecordingProcessor.reset
    write("a.png", png(1000, 400))
    build(page)

    expect(made).to eq(%w[a.png a.png])
    expect(images - before).to match([/\Aa-320-\h{8}\.png\z/, /\Aa-640-\h{8}\.png\z/])
    expect(images.size).to eq(4)
  end

  it "puts a hash of the content and the options in the name, like photo-320-1a2b3c4d.png" do
    build(page)
    before = images
    build(page, "quality" => 50)

    expect(images & before).to be_empty
  end

  it "makes one file for an image that several tags use" do
    build(page * 3)

    expect(made.size).to eq(4)
  end

  it "keeps apart two images with the same name" do
    write("other/a.png", png(1000, 300))
    build('{% image a.png alt="" widths="100" %}{% image other/a.png alt="" widths="100" %}')

    expect(images.size).to eq(2)
  end

  it "writes the files to the folder of the settings with Jekyll::Site#process" do
    html = build(page, "output_dir" => "img")

    expect(html).to include('src="/img/a-640-')
    expect(images("img").size).to eq(4)
  end

  it "keeps the files of the pages that an incremental build does not render" do
    options = { "incremental" => true }
    write("still.html", "---\n---\n{% image b.png alt=\"\" %}")
    build('{% image a.png alt="" %}', {}, options)
    build('{% image a.png alt="again" %}', {}, options)

    expect(images.size).to eq(4)
  end

  it "leaves nothing in the cache when a conversion fails" do
    allow(File).to receive(:write).and_raise(Trysac::JekyllImagePipeline::ProcessingError, "broken")

    expect { build(page) }.to raise_error(Trysac::JekyllImagePipeline::ProcessingError, /\Aimage a\.png: broken/)
    expect(Dir[File.join(folder, "source/.jekyll-cache/image-pipeline/*")]).to be_empty
  end

  it "refuses a processor that writes no file" do
    allow(File).to receive(:write)

    expect { build(page) }.to raise_error(/image a\.png: the processor wrote no file/)
  end

  it "refuses an unknown processor" do
    expect { build(page, "processor" => "gd") }
      .to raise_error(/processor must be one of mini_magick, copy, recording, missing.*: "gd"/)
  end

  it "requires that a processor writes the file" do
    processor = Trysac::JekyllImagePipeline::Processor.new(nil)

    expect([processor.available?, processor.resizes?, processor.formats]).to eq([true, true, []])
    expect { processor.convert(Data.define(:destination).new("x.png")) }.to raise_error(NotImplementedError, /x\.png/)
  end
end
