# frozen_string_literal: true

require_relative 'rq4/version'
require_relative 'rq4/input'
require_relative 'rq4/result'
require_relative 'rq4/valid_mode_dest'
require_relative 'rq4/evaluator'
require_relative 'rq4/computer'
require_relative 'rq4/request_adapter'
require_relative 'rq4/test_vectors'

module Rq4
  module_function

  def compute(input) = Computer.call(input)
  def from_rack_env(env) = RequestAdapter.from_rack_env(env)

  def from_headers(headers, method:, has_body: false)
    RequestAdapter.from_headers(headers, method: method, has_body: has_body)
  end

  def run_test_vectors = TestVectors.run
end

require_relative 'rq4/cli' if File.exist?(File.expand_path('rq4/cli.rb', __dir__))
require_relative 'rq4/rack' if File.exist?(File.expand_path('rq4/rack.rb', __dir__))
