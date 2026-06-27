# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'rspec/core/rake_task'

begin
  require 'gem/release/rake_tasks'
  Gem::Release::RakeTasks.install
rescue LoadError
  # gem-release is a dev-only dependency; not present in production installs.
end

RSpec::Core::RakeTask.new(:spec)

GEM_OWNER = ENV.fetch('GEM_OWNER', 'pinoytech').freeze

task default: %i[spec rubocop]

begin
  require 'rubocop/rake_task'
  RuboCop::RakeTask.new
rescue LoadError
end
