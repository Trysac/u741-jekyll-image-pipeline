# frozen_string_literal: true

require_relative "jekyll_image_pipeline/version"
require_relative "jekyll_image_pipeline/blank_input_error"
require_relative "jekyll_image_pipeline/text"

# The namespace of the Trysac factory's Ruby libraries.
module Trysac
  # Jekyll plugin that makes image sizes, writes responsive picture markup and keeps a cache, with lazy
  # loading and fixed dimensions
  module JekyllImagePipeline
  end
end
