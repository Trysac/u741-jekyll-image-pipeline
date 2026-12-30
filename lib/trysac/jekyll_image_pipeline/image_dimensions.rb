# frozen_string_literal: true

module Trysac
  module JekyllImagePipeline
    # Reads the type and the size of a PNG, JPEG or GIF image from its bytes, with no image program.
    class ImageDimensions
      # The signature of each type.
      SIGNATURES = { "png" => "\x89PNG\r\n\x1A\n".b, "jpeg" => "\xFF\xD8\xFF".b, "gif" => /\AGIF8[79]a/n }.freeze
      # JPEG segments that hold the size: every SOF marker (C4, C8 and CC are other segments).
      SIZE_MARKERS = ((0xC0..0xCF).to_a - [0xC4, 0xC8, 0xCC]).freeze
      # EXIF orientations that turn the image by 90 degrees; browsers show it turned.
      TURNED = (5..8)

      # @return [String] `png`, `jpeg` or `gif`
      attr_reader :type
      # @return [Integer] pixels, as the image is shown
      attr_reader :width
      # @return [Integer] pixels, as the image is shown
      attr_reader :height

      # @param bytes [String] the content of the file
      # @raise [UnsupportedFormatError] when it is another type or it ends before its size
      def initialize(bytes)
        @bytes = bytes.b
        @type, = SIGNATURES.find { |_type, signature| @bytes.start_with?(signature) }
        @width, @height = size
        return if @width&.positive? && @height&.positive?

        raise UnsupportedFormatError, "not a complete PNG, JPEG or GIF image"
      end

      private

      def size
        case type
        when "png" then @bytes[12, 4] == "IHDR" ? @bytes[16, 8].unpack("N2") : nil
        when "gif" then @bytes[6, 4].unpack("v2")
        when "jpeg" then jpeg_size
        end
      end

      def jpeg_size
        turned = false
        each_segment do |marker, body|
          turned = TURNED.cover?(orientation(body)) if marker == 0xE1 && body.start_with?("Exif\0\0")
          next unless SIZE_MARKERS.include?(marker)

          height, width = body.unpack("xn2")
          return turned ? [height, width] : [width, height]
        end
        nil
      end

      # Yields the segments that come before the pixels (marker DA).
      def each_segment
        position = 2
        while (match = @bytes.match(/\G\xFF+([^\xFF\x00])(..)/mn, position))
          marker = match[1].ord
          length = match[2].unpack1("n")
          break if marker == 0xDA || length < 2

          yield marker, @bytes.byteslice(match.end(0), length - 2).to_s
          position = match.end(0) + length - 2
        end
      end

      # The value of tag 0x0112 in the first folder of the EXIF data.
      def orientation(body)
        tiff = body.byteslice(6..)
        short, long = tiff.start_with?("II") ? %w[v V] : %w[n N]
        folder = number(tiff, 4, 4, long)
        entries = Array.new(number(tiff, folder, 2, short)) { |index| folder + 2 + (index * 12) }
        entry = entries.find { |position| number(tiff, position, 2, short) == 0x0112 }
        entry ? number(tiff, entry + 8, 2, short) : 1
      end

      # 0 when the data ends before.
      def number(bytes, position, length, format)
        bytes.byteslice(position, length).to_s.unpack1(format) || 0
      end
    end
  end
end
