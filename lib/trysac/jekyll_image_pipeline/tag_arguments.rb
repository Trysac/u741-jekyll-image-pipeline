# frozen_string_literal: true

require "strscan"

module Trysac
  module JekyllImagePipeline
    # The text of the tag: a path and then options, as `name="text"` or `name: value`. A value with no quotes is a
    # Liquid value: `true`, a number or a variable such as `page.title`.
    class TagArguments
      # A text in quotes.
      QUOTED = /"[^"]*"|'[^']*'/
      # A path with no quotes; it can have Liquid variables.
      PATH = /(?:\{\{.*?\}\}|[^\s"'])+/m
      # One option.
      OPTION = /([a-z]+)\s*[:=]\s*(#{QUOTED}|[^\s"',]+)\s*,?\s*/
      # The options that are written in the `img` element as they are.
      ATTRIBUTES = %w[class id title].freeze
      # Every option.
      OPTIONS = %w[alt widths sizes eager].concat(ATTRIBUTES).freeze

      # @param markup [String] the text of the tag
      # @param context [Liquid::Context] the variables
      def initialize(markup, context)
        @scanner = StringScanner.new(markup.strip)
        @context = context
      end

      # @return [String] the path of the image
      # @raise [InvalidArgumentError] when there is none
      def path
        @path ||= read_path
      end

      # @return [Hash{String => Object}] the options, with `alt` always there
      # @raise [InvalidArgumentError] when one is unknown or repeated, or `alt` is missing
      def options
        @options ||= read_options.tap do |options|
          raise InvalidArgumentError, "alt is required" if options["alt"].nil?

          options["eager"] = eager(options.fetch("eager", false))
        end
      end

      private

      def read_path
        quoted = @scanner.scan(QUOTED)
        text = quoted ? quoted[1..-2] : @scanner.scan(PATH).to_s
        text = Liquid::Template.parse(text).render!(@context) if text.include?("{{")
        @scanner.skip(/\s*,?\s*/)
        raise InvalidArgumentError, "a path is required" if text.strip.empty?

        text.strip
      end

      def read_options
        path
        options = {}
        until @scanner.eos?
          raise InvalidArgumentError, "cannot read #{@scanner.rest.inspect}" unless @scanner.skip(OPTION)

          name = @scanner[1]
          check_name(name, options)
          options[name] = value(@scanner[2])
        end
        options
      end

      def check_name(name, options)
        raise InvalidArgumentError, "#{name} is repeated" if options.key?(name)
        return if OPTIONS.include?(name)

        raise InvalidArgumentError, "unknown option #{name}; the options are #{OPTIONS.join(", ")}"
      end

      def value(text)
        text.match?(/\A#{QUOTED}\z/o) ? text[1..-2] : @context.evaluate(Liquid::Expression.parse(text))
      end

      def eager(value)
        return value.to_s == "true" if ["true", "false", ""].include?(value.to_s)

        raise InvalidArgumentError, "eager must be true or false: #{value.inspect}"
      end
    end
  end
end
