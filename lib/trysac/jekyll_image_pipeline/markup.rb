# frozen_string_literal: true

require "cgi/escape"

module Trysac
  module JekyllImagePipeline
    # The HTML of an image. It is one line, because Markdown ends a block of HTML at an empty line.
    class Markup
      # @param build [Build] the current build
      # @param source [Source] the image
      # @param options [Hash{String => Object}] the options of the tag
      def initialize(build, source, options)
        @build = build
        @source = source
        @options = options
        @widths = options["widths"] ? Settings.widths(options["widths"]) : build.settings.widths
      end

      # @return [String] an `img` element, inside `picture` when there are more formats
      def to_s
        variants = @build.variants(@source, @widths)
        sizes = sizes_for(variants.last.width)
        sources = @build.formats.map do |format|
          srcset = srcset(@build.variants(@source, @widths, format))
          element("source", "type" => "image/#{format}", "srcset" => srcset, "sizes" => sizes)
        end
        image = element("img", image_attributes(variants, sizes))
        sources.empty? ? image : "<picture>#{sources.join}#{image}</picture>"
      end

      private

      def image_attributes(variants, sizes)
        widest = variants.last
        { "src" => widest.url, "srcset" => srcset(variants), "sizes" => sizes,
          "width" => widest.width, "height" => widest.height, "alt" => @options["alt"],
          **@options.slice(*TagArguments::ATTRIBUTES), **loading, "decoding" => "async" }
      end

      def loading
        @options["eager"] ? { "loading" => "eager", "fetchpriority" => "high" } : { "loading" => "lazy" }
      end

      def srcset(variants) = variants.map { |variant| "#{variant.url} #{variant.width}w" }.join(", ")

      # With no setting, the image is as wide as the window up to its own width.
      def sizes_for(width)
        @options["sizes"] || @build.settings.sizes || "(max-width: #{width}px) 100vw, #{width}px"
      end

      def element(name, attributes)
        pairs = attributes.compact.map { |key, value| %( #{key}="#{CGI.escapeHTML(value.to_s)}") }
        "<#{name}#{pairs.join}>"
      end
    end
  end
end
