# frozen_string_literal: true

require 'rake_arbitre'
require 'rake_factory'

require_relative '../../exceptions'
require_relative '../../workflows'

module RakeInfrablocks
  module Tasks
    module Workflows
      class Lint < RakeFactory::Task
        ARGUMENTS = %w[--strict-exit --no-baseline --no-online].freeze

        default_name :lint
        default_description(
          'Lint the GitHub Actions workflows and Dependabot configuration ' \
          'against the CI standard'
        )
        default_prerequisites(['arbitre:ensure'])

        parameter :binary, required: true
        parameter :directory, default: '.'

        action do |t|
          arbitre = RakeArbitre::Arbitre.new(
            binary: t.binary, directory: t.directory
          )
          linted = arbitre.lint(
            config_file: RakeInfrablocks::Workflows::CONFIGURATION,
            arguments: ARGUMENTS
          )
          structured = t.send(:structure_followed?, arbitre.facts)

          unless linted && structured
            raise Exceptions::WorkflowLintFailed,
                  'workflows do not follow the CI standard'
          end
        end

        private

        def structure_followed?(facts)
          findings = RakeInfrablocks::Workflows::Structure.new(facts).findings
          findings.each { |finding| $stdout.puts(finding) }
          findings.empty?
        end
      end
    end
  end
end
