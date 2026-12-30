# frozen_string_literal: true

require "fileutils"

module Trysac
  module JekyllImagePipeline
    # Files made in this build and in earlier ones. The name has a hash of all that the content depends on, so a file
    # that exists is never old.
    class Cache
      # @param folder [String] where the files are
      def initialize(folder)
        @folder = folder
      end

      # @param name [String] the name of the file
      # @yieldparam path [String] where to write the file, when it does not exist
      # @return [String] the path of the file
      # @raise [ProcessingError] when the block writes nothing
      def fetch(name)
        path = File.join(@folder, name)
        return path if File.file?(path)

        FileUtils.mkdir_p(@folder)
        partial = File.join(@folder, "partial-#{name}")
        yield partial
        raise ProcessingError, "the processor wrote no file" unless File.size?(partial)

        File.rename(partial, path)
        path
      ensure
        FileUtils.rm_f(partial) if partial
      end
    end
  end
end
