# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllImagePipeline::MiniMagickProcessor do
  subject(:processor) { described_class.new(Trysac::JekyllImagePipeline::Settings.from("quality" => 70)) }

  describe "with a double of the program" do
    let(:commands) { [] }

    # Runs no program: keeps the arguments and answers the text.
    def answer(text)
      allow(MiniMagick).to receive(:convert) do |**, &block|
        tool = MiniMagick::Tool.new("convert")
        block.call(tool)
        commands << tool.args
        text
      end
    end

    def fail_with(message) = allow(MiniMagick).to(receive(:convert).and_raise(MiniMagick::Error, message))

    def conversion(format)
      Trysac::JekyllImagePipeline::Conversion.new(
        source: File.join(SiteHelper::FIXTURES, "photo.jpg"), type: "jpeg", destination: "out.#{format}",
        format:, width: 300, height: 200
      )
    end

    it "asks only once for the program" do
      answer("Version: ImageMagick 6.9.12")

      expect([processor.available?, processor.available?]).to eq([true, true])
      expect(commands).to eq([["-version"]])
    end

    it "is not available when another program has the name" do
      answer("Converts a FAT volume to NTFS.")

      expect(processor).not_to be_available
      expect(processor.formats).to eq([])
    end

    it "is not available when the program is missing" do
      fail_with("executable not found")

      expect(processor).not_to be_available
    end

    it "finds the formats it can write in both versions of the list" do
      answer("ImageMagick\n     AVIF  HEIC      r--   AV1\n     WEBP* WEBP      rw-   WebP")
      older = processor.formats
      answer("ImageMagick\n     AVIF* rw+   AV1\n     WEBP* r--   WebP")

      expect([older, described_class.new(nil).formats]).to eq([["webp"], ["avif"]])
    end

    it "gives the size, the quality and the type of the image" do
      answer("")
      processor.convert(conversion("webp"))
      processor.convert(conversion("png"))

      expect(commands.first).to eq(["jpeg:-[0]", "-auto-orient", "-resize", "300x200!", "+profile", "!icc,*",
                                    "-quality", "70", "webp:out.webp"])
      expect(commands.last).not_to include("-quality")
    end

    it "says that the program failed" do
      fail_with("no decode delegate")

      expect { processor.convert(conversion("webp")) }
        .to raise_error(Trysac::JekyllImagePipeline::ProcessingError, "ImageMagick failed: no decode delegate")
    end
  end

  describe "with ImageMagick", :conformance do
    before do
      skip "ImageMagick is not installed" unless processor.available?
      %w[photo.png photo.jpg logo.gif].each { |name| write(name, fixture(name)) }
    end

    def sizes
      images.to_h do |name|
        image = Trysac::JekyllImagePipeline::ImageDimensions
                .new(File.binread(File.join(folder, "site/assets/image-pipeline", name)))
        [without_hash(name), [image.type, image.width, image.height]]
      end
    end

    it "makes real images of the sizes that the page says" do
      build('{% image photo.png alt="" widths="320" %}{% image photo.jpg alt="" widths="150" %}' \
            '{% image logo.gif alt="" widths="60" %}', { "processor" => "mini_magick", "formats" => [] })

      expect(sizes).to eq("photo-320-HASH.png" => ["png", 320, 160], "photo-150-HASH.jpg" => ["jpeg", 150, 100],
                          "logo-60-HASH.gif" => ["gif", 60, 30])
    end

    it "makes a real WebP image" do
      skip "this ImageMagick cannot write WebP" unless processor.formats.include?("webp")
      build('{% image photo.jpg alt="" widths="150" %}', "processor" => "mini_magick")
      made = images.find { |name| name.end_with?(".webp") }

      expect(File.binread(File.join(folder, "site/assets/image-pipeline", made), 12)).to match(/\ARIFF....WEBP\z/mn)
    end

    it "fails the build for a damaged image" do
      write("photo.png", png(1000, 500))

      expect { build('{% image photo.png alt="" %}', "processor" => "mini_magick") }
        .to raise_error(Trysac::JekyllImagePipeline::ProcessingError, /\Aimage photo\.png: ImageMagick failed/)
    end
  end
end
