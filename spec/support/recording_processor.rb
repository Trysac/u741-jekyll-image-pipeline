# frozen_string_literal: true

# The processor double of the specs: it writes a text instead of an image and remembers each conversion.
class RecordingProcessor < Trysac::JekyllImagePipeline::Processor
  class << self
    attr_accessor :conversions, :formats

    def reset
      self.conversions = []
      self.formats = []
    end
  end

  def convert(conversion)
    self.class.conversions << conversion
    File.write(conversion.destination, "#{conversion.format} #{conversion.width}x#{conversion.height}")
  end

  def formats = self.class.formats
end

# The same with its program missing.
class MissingProcessor < RecordingProcessor
  def available? = false
end

Trysac::JekyllImagePipeline.register_processor("recording", RecordingProcessor)
Trysac::JekyllImagePipeline.register_processor("missing", MissingProcessor)
