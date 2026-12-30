# frozen_string_literal: true

require "digest"

module Trysac
  module JekyllImagePipeline
    # An image of the site.
    class Source
      # @return [String] the full path of the file
      attr_reader :path
      # @return [String] the SHA-256 of the content
      attr_reader :digest

      # @param folder [String] the source folder of the site
      # @param path [String] a path from that folder
      # @raise [PathTraversalError] when the path or a symbolic link leaves the folder
      # @raise [SourceNotFoundError] when there is no such file
      # @raise [UnsupportedFormatError] when it is not a PNG, JPEG or GIF image
      def initialize(folder, path)
        @path = locate(folder, path)
        bytes = File.binread(@path)
        @digest = Digest::SHA256.hexdigest(bytes)
        @dimensions = ImageDimensions.new(bytes)
      end

      # @return [Integer] pixels
      def width = @dimensions.width

      # @return [Integer] pixels
      def height = @dimensions.height

      # @return [String] `png`, `jpeg` or `gif`
      def type = @dimensions.type

      # @return [String] the extension of the file, in lower case and with no dot
      def extension = File.extname(path).delete_prefix(".").downcase

      # @return [String] the name of the file with only letters, digits and hyphens, safe in `srcset`
      def slug
        slug = Jekyll::Utils.slugify(File.basename(path, ".*"), mode: "latin").to_s
        slug.empty? ? "image" : slug
      end

      # @param widths [Array<Integer>] the widths asked for
      # @return [Array<Integer>] the widths to make: none is above the width of the image
      def fit(widths) = widths.map { |wanted| [wanted, width].min }.uniq.sort

      # @param width [Integer] pixels
      # @return [Integer] the height that keeps the ratio
      def height_for(width) = [(height * width / self.width.to_f).round, 1].max

      private

      def locate(folder, path)
        full = File.expand_path(File.join(folder, path))
        raise PathTraversalError, "the path leaves the site" unless inside?(File.expand_path(folder), full)
        raise SourceNotFoundError, "file not found" unless File.file?(full)
        return full if inside?(File.realpath(folder), File.realpath(full))

        raise PathTraversalError, "the link leaves the site"
      end

      def inside?(folder, path) = path.start_with?("#{folder.chomp("/")}/")
    end
  end
end
