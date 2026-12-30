# frozen_string_literal: true

require "jekyll"
require_relative "jekyll_image_pipeline/version"
require_relative "jekyll_image_pipeline/error"
require_relative "jekyll_image_pipeline/settings"
require_relative "jekyll_image_pipeline/image_dimensions"
require_relative "jekyll_image_pipeline/source"
require_relative "jekyll_image_pipeline/processor"
require_relative "jekyll_image_pipeline/copy_processor"
require_relative "jekyll_image_pipeline/mini_magick_processor"
require_relative "jekyll_image_pipeline/toolchain"
require_relative "jekyll_image_pipeline/cache"
require_relative "jekyll_image_pipeline/generated_file"
require_relative "jekyll_image_pipeline/build"
require_relative "jekyll_image_pipeline/generator"
require_relative "jekyll_image_pipeline/tag_arguments"
require_relative "jekyll_image_pipeline/markup"
require_relative "jekyll_image_pipeline/image_tag"

# Namespace of the Trysac gems.
module Trysac
  # Jekyll plugin that makes image sizes at build time and writes responsive markup for them.
  module JekyllImagePipeline
    @processors = {}

    # Makes a processor available to the `processor` key of `_config.yml`.
    #
    # @param name [String] the name used in the configuration
    # @param processor_class [Class] a subclass of {Processor}
    # @return [void]
    def self.register_processor(name, processor_class)
      @processors[name] = processor_class
    end

    # @param name [String] the name used in the configuration
    # @return [Class] the subclass of {Processor} registered with that name
    # @raise [InvalidArgumentError] when no processor has that name
    def self.processor_class(name)
      @processors.fetch(name) do
        raise InvalidArgumentError, "processor must be one of #{@processors.keys.join(", ")}: #{name.inspect}"
      end
    end

    register_processor("mini_magick", MiniMagickProcessor)
    register_processor("copy", CopyProcessor)
  end
end

Liquid::Template.register_tag("image", Trysac::JekyllImagePipeline::ImageTag)
