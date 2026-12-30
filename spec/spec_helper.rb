# frozen_string_literal: true

require "trysac/jekyll_image_pipeline"
require_relative "support/recording_processor"
require_relative "support/site_helper"

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
  config.disable_monkey_patching!
  config.warnings = true
  config.order = :random
  Kernel.srand config.seed

  config.include SiteHelper
  config.around do |example|
    Dir.mktmpdir("image-pipeline") do |folder|
      self.folder = folder
      example.run
    end
  end
  config.before do
    RecordingProcessor.reset
    start_log
  end
end
