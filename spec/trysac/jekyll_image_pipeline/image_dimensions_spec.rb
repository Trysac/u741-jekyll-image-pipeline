# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllImagePipeline::ImageDimensions do
  def read(bytes)
    image = described_class.new(bytes)
    [image.type, image.width, image.height]
  end

  def segment(marker, body) = "\xFF".b + [marker, body.bytesize + 2].pack("Cn") + body.b

  def jpeg(*segments) = "\xFF\xD8".b + segments.join

  def frame(width, height) = segment(0xC0, [8, height, width, 3].pack("Cn2C"))

  def exif(orientation, order)
    short, long, mark = order == :little ? %w[v V II] : %w[n N MM]
    other = [0x0100, 3, 1, 9, 0].pack("#{short}2#{long}#{short}2")
    turned = [0x0112, 3, 1, orientation, 0].pack("#{short}2#{long}#{short}2")
    segment(0xE1, "Exif\0\0#{mark}".b + [42, 8, 2].pack("#{short}#{long}#{short}") + other + turned)
  end

  it "reads the PNG, JPEG and GIF of a fixture of 3 files" do
    sizes = %w[photo.png photo.jpg logo.gif].map { |name| read(fixture(name)) }

    expect(sizes).to eq([["png", 1000, 500], ["jpeg", 600, 400], ["gif", 120, 60]])
  end

  it "skips the other segments of a JPEG" do
    thumbnail = segment(0xE0, "JFIF\0\xFF\xC0\x00\x11\x08\x00\x01\x00\x01")
    tables = segment(0xC4, "x" * 20)

    expect(read(jpeg(thumbnail, "\xFF\xFF".b, tables, frame(300, 200)))).to eq(["jpeg", 300, 200])
  end

  it "reads a size that comes after 64 KB of metadata" do
    expect(read(jpeg(*Array.new(3) { segment(0xE2, "x" * 60_000) }, frame(300, 200)))).to eq(["jpeg", 300, 200])
  end

  it "swaps the sides of a JPEG that is shown turned" do
    sizes = [[6, :little], [8, :big], [3, :big]].map { |value, order| read(jpeg(exif(value, order), frame(300, 200))) }

    expect(sizes).to eq([["jpeg", 200, 300], ["jpeg", 200, 300], ["jpeg", 300, 200]])
  end

  it "accepts damaged EXIF data" do
    expect(read(jpeg(segment(0xE1, "Exif\0\0II"), frame(300, 200)))).to eq(["jpeg", 300, 200])
  end

  it "refuses every file that is cut before its size" do
    files = [fixture("photo.png").byteslice(0, 23), fixture("logo.gif").byteslice(0, 9),
             jpeg(frame(300, 200)).byteslice(0, 8), jpeg(segment(0xDA, "x")), ""]

    files.each do |bytes|
      expect { described_class.new(bytes) }
        .to raise_error(Trysac::JekyllImagePipeline::UnsupportedFormatError, "not a complete PNG, JPEG or GIF image")
    end
  end

  it "refuses other types and an image with no size" do
    ["<svg/>", "RIFF\x00\x00\x00\x00WEBP", png(0, 10)].each do |bytes|
      expect { described_class.new(bytes) }.to raise_error(Trysac::JekyllImagePipeline::UnsupportedFormatError)
    end
  end
end
