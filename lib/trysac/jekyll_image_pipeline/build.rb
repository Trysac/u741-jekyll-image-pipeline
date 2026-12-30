# frozen_string_literal: true

module Trysac
  module JekyllImagePipeline
    # One size of an image in the site.
    #
    # @!attribute [r] url
    #   @return [String] the address, with the `baseurl`
    # @!attribute [r] width
    #   @return [Integer] pixels
    # @!attribute [r] height
    #   @return [Integer] pixels
    Variant = Data.define(:url, :width, :height)

    # The images of one build of a site.
    class Build
      # @return [Settings]
      attr_reader :settings

      # @param site [Jekyll::Site]
      def initialize(site)
        @site = site
        @settings = Settings.from(site.config["image_pipeline"])
        @cache = Cache.new(File.join(site.cache_dir, "image-pipeline"))
        @sources = {}
        @published = {}
      end

      # @param path [String] a path from the source folder of the site
      # @return [Source]
      def source(path) = @sources[path] ||= Source.new(@site.source, path)

      # @return [Array<String>] the formats to write besides the one of the image
      def formats = toolchain.formats

      # Makes the files that are missing and adds them to the site.
      #
      # @param source [Source] the image
      # @param widths [Array<Integer>] the widths asked for
      # @param format [String] what to write
      # @return [Array<Variant>] from the narrowest to the widest
      def variants(source, widths, format = source.type)
        widths = toolchain.processor.resizes? ? source.fit(widths) : [source.width]
        widths.map { |width| variant(source, width, format) }
      end

      private

      def toolchain = @toolchain ||= Toolchain.new(settings)

      def variant(source, width, format)
        height = source.height_for(width)
        extension = format == source.type ? source.extension : format
        name = "#{source.slug}-#{width}-#{hash_of(source)}.#{extension}"
        publish(name) do |destination|
          toolchain.processor.convert(
            Conversion.new(source: source.path, type: source.type, destination:, format:, width:, height:)
          )
        end
        Variant.new(url: url(name), width:, height:)
      end

      # The content and every option that changes the files.
      def hash_of(source)
        Digest::SHA256.hexdigest([source.digest, toolchain.processor.class, settings.quality, VERSION].join("\n"))[0, 8]
      end

      def publish(name, &)
        @published[name] ||= GeneratedFile.new(@site, @cache.fetch(name, &), settings.output_dir).tap do |file|
          @site.static_files << file
        end
      end

      def url(name)
        base = @site.config["baseurl"].to_s.delete_suffix("/")
        base = "/#{base}" unless base.empty? || base.start_with?("/")
        "#{base}/#{settings.output_dir}/#{name}"
      end
    end
  end
end
