# frozen_string_literal: true

module Trysac
  module JekyllImagePipeline
    # The Liquid tag `image`: `{% image photo.png alt="A cat" %}`.
    class ImageTag < Liquid::Tag
      # @param tag_name [String] `image`
      # @param markup [String] the path and the options
      # @param tokens [Object] the rest of the template, which this tag does not use
      def initialize(tag_name, markup, tokens)
        super
        @markup = markup
      end

      # @param context [Liquid::Context]
      # @return [String] the HTML of the image
      # @raise [Error] with the image and the page in the message
      def render(context)
        arguments = TagArguments.new(@markup, context)
        path = arguments.path
        html(context.registers[:site], arguments, page_path(context))
      rescue Error => e
        raise e.class, "#{["image", path].compact.join(" ")}: #{e.message} (in #{page_path(context)})"
      end

      private

      def html(site, arguments, page)
        options = arguments.options
        build = build_of(site)
        source = build.source(arguments.path)
        # So `--incremental` renders the page again when the image changes.
        site.regenerator.add_dependency(site.in_source_dir(page), source.path)
        Markup.new(build, source, options).to_s
      end

      def build_of(site)
        site.generators.grep(Generator).first&.build ||
          raise(Error, "the plugin was loaded after the site started to build")
      end

      def page_path(context) = context.registers.dig(:page, "path") || "a page with no path"
    end
  end
end
