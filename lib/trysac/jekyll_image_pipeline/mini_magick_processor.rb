# frozen_string_literal: true

require "mini_magick"

module Trysac
  module JekyllImagePipeline
    # Makes the images with ImageMagick 6 or 7.
    class MiniMagickProcessor < Processor
      # Formats where the `quality` setting is the loss of detail.
      LOSSY = %w[avif jpeg webp].freeze

      # Runs the program, because Windows has another one with the name `convert`.
      #
      # @return [Boolean] whether ImageMagick answers
      def available?
        return @available if defined?(@available)

        @available = ask("-version").include?("ImageMagick")
      end

      # @return [Array<String>] the formats of {Settings::FORMATS} that this ImageMagick can write
      def formats
        @formats ||= writable(available? ? ask("-list", "format") : "")
      end

      # The image goes in through the standard input, so its name is never read as an ImageMagick expression.
      # Only the first frame is used. The metadata is removed, except the colour profile.
      #
      # @param conversion [Conversion] what to make
      # @return [void]
      # @raise [ProcessingError] when ImageMagick fails
      def convert(conversion)
        MiniMagick.convert(stdin: File.binread(conversion.source), warnings: false) do |command|
          command.merge!(["#{conversion.type}:-[0]", *operations(conversion)])
          command << "#{conversion.format}:#{conversion.destination}"
        end
      rescue MiniMagick::Error => e
        raise ProcessingError, "ImageMagick failed: #{e.message}"
      end

      private

      def operations(conversion)
        quality = LOSSY.include?(conversion.format) ? ["-quality", settings.quality] : []
        ["-auto-orient", "-resize", "#{conversion.width}x#{conversion.height}!", "+profile", "!icc,*", *quality]
      end

      def ask(*arguments)
        MiniMagick.convert(warnings: false) { |command| command.merge!(arguments) }
      rescue MiniMagick::Error
        ""
      end

      # Reads lines such as `WEBP* WEBP      rw+   WebP Image Format`; the second letter of the mode is `w`.
      def writable(list)
        Settings::FORMATS.select { |format| list.match?(/^\s*#{format}\*?\s+(?:\S+\s+)?[r-]w[+-]/i) }
      end
    end
  end
end
