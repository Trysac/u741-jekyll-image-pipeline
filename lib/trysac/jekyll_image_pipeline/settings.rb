# frozen_string_literal: true

module Trysac
  module JekyllImagePipeline
    # The `image_pipeline` section of `_config.yml`, checked and with the defaults filled in.
    Settings = Data.define(:widths, :sizes, :formats, :quality, :processor, :output_dir)

    # Reads and checks the section.
    class Settings
      # The values of the keys that `_config.yml` leaves out.
      DEFAULTS = {
        "widths" => [320, 640], "sizes" => nil, "formats" => ["webp"], "quality" => 82,
        "processor" => "mini_magick", "output_dir" => "assets/image-pipeline"
      }.freeze
      # The formats that can be added to the one of the image.
      FORMATS = %w[avif webp].freeze

      class << self
        # @param section [Hash, nil] the `image_pipeline` section
        # @return [Settings]
        # @raise [InvalidArgumentError] when a key or a value cannot be used
        def from(section)
          values = DEFAULTS.merge(known(section || {}))
          new(widths: widths(values["widths"]), sizes: values["sizes"], formats: formats(values["formats"]),
              quality: quality(values["quality"]), processor: values["processor"],
              output_dir: output_dir(values["output_dir"]))
        rescue InvalidArgumentError => e
          raise InvalidArgumentError, "image_pipeline: #{e.message}"
        end

        # @param value [Array<Integer>, Integer, String] widths, or a text such as `320,640`
        # @return [Array<Integer>]
        # @raise [InvalidArgumentError] when there is no width or one is not a whole number above 0
        def widths(value)
          list = value.is_a?(String) ? value.split(",") : Array(value)
          numbers = list.map { |width| Integer(width.to_s.strip, 10, exception: false) }
          return numbers if numbers.any? && numbers.all? { |number| number&.positive? }

          raise InvalidArgumentError, "widths must be whole numbers above 0, such as 320,640: #{value.inspect}"
        end

        private

        def known(section)
          raise InvalidArgumentError, "expected keys and values: #{section.inspect}" unless section.is_a?(Hash)

          unknown = section.keys - DEFAULTS.keys
          return section if unknown.empty?

          raise InvalidArgumentError, "unknown key #{unknown.join(", ")}; the keys are #{DEFAULTS.keys.join(", ")}"
        end

        def formats(value)
          formats = Array(value).uniq
          return formats if (formats - FORMATS).empty?

          raise InvalidArgumentError, "formats must be a list of #{FORMATS.join(", ")}: #{value.inspect}"
        end

        def quality(value)
          return value if value.is_a?(Integer) && value.between?(1, 100)

          raise InvalidArgumentError, "quality must be a whole number from 1 to 100: #{value.inspect}"
        end

        def output_dir(value)
          parts = value.to_s.split("/").reject(&:empty?)
          return parts.join("/") if parts.any? && parts.all? { |part| part.match?(/\A[\w-][\w.-]*\z/) }

          raise InvalidArgumentError, "output_dir must be a folder inside the site: #{value.inspect}"
        end
      end
    end
  end
end
