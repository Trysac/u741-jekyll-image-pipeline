# frozen_string_literal: true

module Trysac
  module JekyllImagePipeline
    # What a processor has to make.
    #
    # @!attribute [r] source
    #   @return [String] the path of the image to read
    # @!attribute [r] type
    #   @return [String] what the image is: `png`, `jpeg` or `gif`
    # @!attribute [r] destination
    #   @return [String] the path of the file to write
    # @!attribute [r] format
    #   @return [String] what to write: `png`, `jpeg`, `gif` or one of {Processor#formats}
    # @!attribute [r] width
    #   @return [Integer] pixels
    # @!attribute [r] height
    #   @return [Integer] pixels
    Conversion = Data.define(:source, :type, :destination, :format, :width, :height)

    # Base class of the processors: makes the files of the images. Register a subclass with
    # {JekyllImagePipeline.register_processor}.
    class Processor
      # @return [Settings]
      attr_reader :settings

      # @param settings [Settings] the settings of the site
      def initialize(settings)
        @settings = settings
      end

      # Writes one file.
      #
      # @param conversion [Conversion] what to make
      # @return [void]
      # @raise [ProcessingError] when the file cannot be made
      def convert(conversion)
        raise NotImplementedError, "#{self.class} must write #{conversion.destination}"
      end

      # @return [Boolean] whether the program it needs is installed
      def available? = true

      # @return [Boolean] whether it can make other sizes than the original
      def resizes? = true

      # @return [Array<String>] the formats it can write besides the one of the image
      def formats = []
    end
  end
end
