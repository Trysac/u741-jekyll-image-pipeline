# frozen_string_literal: true

module Trysac
  module JekyllImagePipeline
    # The processor and the formats of a build. It prints at most one warning, when it is made.
    class Toolchain
      # @return [Processor] the one of the settings, or {CopyProcessor} when its program is missing
      attr_reader :processor
      # @return [Array<String>] the formats to write besides the one of the image
      attr_reader :formats

      # @param settings [Settings] the settings of the site
      def initialize(settings)
        wanted = JekyllImagePipeline.processor_class(settings.processor).new(settings)
        @processor = wanted.available? ? wanted : CopyProcessor.new(settings)
        @formats = settings.formats & processor.formats
        message = warning(settings, wanted)
        Jekyll.logger.warn("Image Pipeline:", message) if message
      end

      private

      def warning(settings, wanted)
        missing = (settings.formats - formats).join(", ")
        if !wanted.available?
          "the program of #{settings.processor} is not installed; images are copied in their original size only"
        elsif !processor.resizes?
          "#{settings.processor} makes no sizes; images are copied in their original size only"
        elsif !missing.empty?
          "#{settings.processor} cannot write #{missing}; the images have only their own format"
        end
      end
    end
  end
end
