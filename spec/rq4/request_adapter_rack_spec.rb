# frozen_string_literal: true

require 'spec_helper'
require 'rack'
require 'rq4'

RSpec.describe Rq4::RequestAdapter, '.from_rack_env' do
  it 'parses a real Rack environment hash' do
    env = Rack::MockRequest.env_for('/foo', method: 'POST',
                                            input: '{"a":1}',
                                            'CONTENT_TYPE' => 'application/json',
                                            'HTTP_SEC_FETCH_MODE' => 'cors',
                                            'HTTP_SEC_FETCH_DEST' => 'empty',
                                            'HTTP_USER_AGENT' => 'curl/8.7.1')
    input = described_class.from_rack_env(env)
    expect(input.method).to eq('POST')
    expect(input.headers['sec-fetch-mode']).to eq('cors')
    expect(input.headers['sec-fetch-dest']).to eq('empty')
    expect(input.headers['content-type']).to eq('application/json')
    expect(input.headers['user-agent']).to eq('curl/8.7.1')
    expect(input.has_body).to be(true)
  end

  it 'handles a GET request with no body' do
    env = Rack::MockRequest.env_for('/', method: 'GET')
    input = described_class.from_rack_env(env)
    expect(input.method).to eq('GET')
    expect(input.has_body).to be(false)
  end
end
