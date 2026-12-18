# frozen_string_literal: true

require 'rake_arbitre'

require_relative '../tasks'

module RakeInfrablocks
  module TaskSets
    class Workflows
      ARBITRE_VERSION = '3.0.0'

      def self.define(...)
        new(...).define_on(Rake.application)
      end

      def initialize(opts = {})
        @opts = opts
      end

      def define_on(application)
        in_namespaces(application, [@opts[:namespace], :workflows].compact) do
          arbitre = RakeArbitre.define_installation_tasks(version:, path:)
          Tasks::Workflows::Lint.define(binary: arbitre.binary, directory:)
        end
        self
      end

      private

      def in_namespaces(application, namespaces, &block)
        return block.call if namespaces.empty?

        application.in_namespace(namespaces.first) do
          in_namespaces(application, namespaces.drop(1), &block)
        end
      end

      # The standard is written against one version of arbitre, so the gem
      # pins it.
      def version
        @opts[:version] || ARBITRE_VERSION
      end

      # Outside the repository, so that no repository has to ignore it.
      def path
        @opts[:path] || File.join(
          ENV['XDG_CACHE_HOME'] || File.join(Dir.home, '.cache'),
          'rake_infrablocks', 'arbitre', version
        )
      end

      def directory
        @opts[:directory] || '.'
      end
    end
  end
end
