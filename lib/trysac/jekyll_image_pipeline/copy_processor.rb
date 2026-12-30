# frozen_string_literal: true

require "fileutils"

module Trysac
  module JekyllImagePipeline
    # Copies the images as they are. It needs no image program and makes no other size.
    class CopyProcessor < Processor
      # @param conversion [Conversion] what to copy
      # @return [void]
      def convert(conversion) = FileUtils.cp(conversion.source, conversion.destination)

      # @return [Boolean] always false
      def resizes? = false
    end
  end
end
