# frozen_string_literal: true

require 'simplecov'
SimpleCov.start

require 'bundler/setup'

require 'rake'
require 'support/shared_contexts/rake'
require 'support/matchers'
require 'support/fake_arbitre'
require 'support/workflow_facts'

require 'rake_infrablocks'

RSpec.configure do |config|
  config.example_status_persistence_file_path = '.rspec_status'

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
