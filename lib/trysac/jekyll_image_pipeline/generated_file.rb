# frozen_string_literal: true

module Trysac
  module JekyllImagePipeline
    # A file of the cache as a file of the site, so Jekyll writes it and its clean-up does not delete it.
    class GeneratedFile < Jekyll::StaticFile
      # @param site [Jekyll::Site]
      # @param path [String] the file in the cache
      # @param folder [String] the folder of the site it goes to
      def initialize(site, path, folder)
        super(site, File.dirname(path), folder, File.basename(path))
      end

      # @return [String] the file in the cache
      def path = File.join(@base, @name)
    end
  end
end
