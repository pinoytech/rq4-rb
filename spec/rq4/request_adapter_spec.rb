# frozen_string_literal: true

require 'spec_helper'
require 'rq4'

RSpec.describe Rq4::RequestAdapter do
  describe '.from_rack_env' do
    it 'extracts method from REQUEST_METHOD' do
      env = { 'REQUEST_METHOD' => 'POST' }
      input = described_class.from_rack_env(env)
      expect(input.method).to eq('POST')
    end

    it 'defaults method to GET when REQUEST_METHOD is missing' do
      input = described_class.from_rack_env({})
      expect(input.method).to eq('GET')
    end

    it 'converts HTTP_* env keys to lowercase, hyphenated header names' do
      env = {
        'REQUEST_METHOD' => 'GET',
        'HTTP_SEC_FETCH_MODE' => 'cors',
        'HTTP_ACCEPT_LANGUAGE' => 'en-US',
        'HTTP_USER_AGENT' => 'curl/8.7.1'
      }
      input = described_class.from_rack_env(env)
      expect(input.headers['sec-fetch-mode']).to eq('cors')
      expect(input.headers['accept-language']).to eq('en-US')
      expect(input.headers['user-agent']).to eq('curl/8.7.1')
    end

    it 'reads CONTENT_TYPE and CONTENT_LENGTH into the headers hash' do
      env = {
        'REQUEST_METHOD' => 'POST',
        'CONTENT_TYPE' => 'application/json',
        'CONTENT_LENGTH' => '42'
      }
      input = described_class.from_rack_env(env)
      expect(input.headers['content-type']).to eq('application/json')
      expect(input.headers['content-length']).to eq('42')
    end

    it 'sets has_body to true for POST even without content-length (method-class fallback)' do
      input = described_class.from_rack_env({ 'REQUEST_METHOD' => 'POST' })
      expect(input.has_body).to be(true)
    end

    it 'sets has_body to true when content-length is positive' do
      input = described_class.from_rack_env({ 'REQUEST_METHOD' => 'POST', 'CONTENT_LENGTH' => '42' })
      expect(input.has_body).to be(true)
    end

    it 'sets has_body to false for GET with no body markers' do
      input = described_class.from_rack_env({ 'REQUEST_METHOD' => 'GET' })
      expect(input.has_body).to be(false)
    end

    it 'sets has_body to true when transfer-encoding is present' do
      env = { 'REQUEST_METHOD' => 'POST', 'HTTP_TRANSFER_ENCODING' => 'chunked' }
      input = described_class.from_rack_env(env)
      expect(input.has_body).to be(true)
    end
  end

  describe '.from_headers' do
    it 'constructs an Input from explicit headers and method' do
      input = described_class.from_headers({ 'sec-fetch-mode' => 'cors' }, method: 'GET')
      expect(input.method).to eq('GET')
      expect(input.headers['sec-fetch-mode']).to eq('cors')
    end

    it 'defaults has_body to false' do
      input = described_class.from_headers({}, method: 'GET')
      expect(input.has_body).to be(false)
    end

    it 'accepts has_body: true' do
      input = described_class.from_headers({ 'content-length' => '10' }, method: 'POST', has_body: true)
      expect(input.has_body).to be(true)
    end
  end
end
