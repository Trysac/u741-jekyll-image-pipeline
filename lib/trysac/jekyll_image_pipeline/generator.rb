# frozen_string_literal: true

module Trysac
  module JekyllImagePipeline
    # Starts a {Build} each time Jekyll builds the site. It runs before the other generators, which may render tags.
    class Generator < Jekyll::Generator
      safe true
      priority :highest

      # @return [Build, nil] the current build
      attr_reader :build

      # @param site [Jekyll::Site]
      # @return [void]
      # @raise [InvalidArgumentError] when the configuration cannot be used
      def generate(site)
        @build = Build.new(site)
        # With `--incremental` the pages that did not change are not rendered and do not name their images.
        site.keep_files |= [build.settings.output_dir] if site.incremental?
      end
    end
  end
end
