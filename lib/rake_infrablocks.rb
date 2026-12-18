# frozen_string_literal: true

require 'rake_infrablocks/version'
require 'rake_infrablocks/exceptions'
require 'rake_infrablocks/workflows'
require 'rake_infrablocks/tasks'
require 'rake_infrablocks/task_sets'

module RakeInfrablocks
  def self.define_workflow_tasks(opts = {})
    RakeInfrablocks::TaskSets::Workflows.define(opts)
  end
end
