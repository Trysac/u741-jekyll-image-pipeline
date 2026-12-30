# frozen_string_literal: true

module Trysac
  module JekyllImagePipeline
    # Base class of the errors of this plugin. An error stops the build.
    class Error < StandardError
    end

    # The tag or the configuration has a value that cannot be used.
    class InvalidArgumentError < Error
    end

    # The image does not exist.
    class SourceNotFoundError < Error
    end

    # The path leaves the folder of the site.
    class PathTraversalError < Error
    end

    # The image program failed.
    class ProcessingError < Error
    end

    # The file is not a complete PNG, JPEG or GIF image.
    class UnsupportedFormatError < Error
    end
  end
end
