# frozen_string_literal: true

require "logger"
require "stringio"
require "tmpdir"

# Builds real sites with Jekyll in the temporary folder of the example.
module SiteHelper
  FIXTURES = File.expand_path("../fixtures/images", __dir__)

  attr_accessor :folder
  attr_reader :log

  def start_log
    @log = StringIO.new
    Jekyll.logger = Logger.new(log)
  end

  def warnings = log.string.lines.grep(/WARN.*Image Pipeline/)

  def write(path, content)
    full = File.join(folder, "source", path)
    FileUtils.mkdir_p(File.dirname(full))
    File.binwrite(full, content)
  end

  def fixture(name) = File.binread(File.join(FIXTURES, name))

  def site(pipeline = {}, options = {})
    paths = { "source" => File.join(folder, "source"), "destination" => File.join(folder, "site") }
    pipeline = { "processor" => "recording" }.merge(pipeline)
    Jekyll::Site.new(Jekyll.configuration({ "image_pipeline" => pipeline, **options, **paths }))
  end

  # Builds a page with the text and returns its HTML.
  def build(text, pipeline = {}, options = {})
    write("index.html", "---\ntitle: Cats & dogs\n---\n#{text}")
    site(pipeline, options).process
    output("index.html")
  end

  def output(path) = File.read(File.join(folder, "site", path))

  # The paths of the images in the built site.
  def images(output_dir = "assets/image-pipeline")
    Dir.children(File.join(folder, "site", output_dir)).sort
  end

  # Replaces the hashes, which depend on the image and on the options.
  def without_hash(text) = text.gsub(/-\h{8}\./, "-HASH.")

  # The start of a PNG file; nothing in the plugin reads the rest.
  def png(width, height)
    ["\x89PNG\r\n\x1A\n".b, 13, "IHDR", width, height, 8, 2].pack("a8Na4N2C2x3")
  end
end
