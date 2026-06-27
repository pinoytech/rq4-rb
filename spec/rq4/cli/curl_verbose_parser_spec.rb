# frozen_string_literal: true

require 'spec_helper'
require 'rq4/cli'

RSpec.describe Rq4::Cli::CurlVerboseParser do
  describe '.parse' do
    it 'returns an empty hash for empty input' do
      expect(described_class.parse('')).to eq({})
    end

    it 'parses request headers from `> Header: value` lines' do
      text = "> User-Agent: curl/8.7.1\n> Accept: */*\n"
      result = described_class.parse(text)
      expect(result).to eq('User-Agent' => 'curl/8.7.1', 'Accept' => '*/*')
    end

    it 'skips curl info lines starting with *' do
      text = "* Trying 1.2.3.4...\n* Connected to example.com\n> User-Agent: curl/8.7.1\n"
      result = described_class.parse(text)
      expect(result).to eq('User-Agent' => 'curl/8.7.1')
    end

    it 'skips response header lines starting with <' do
      text = "< HTTP/2 200\n< content-type: text/html\n> User-Agent: curl/8.7.1\n"
      result = described_class.parse(text)
      expect(result).to eq('User-Agent' => 'curl/8.7.1')
    end

    it 'parses HTTP/2 pseudo-headers' do
      text = ":method: GET\n:scheme: https\n:authority: example.com\n:path: /foo\n"
      result = described_class.parse(text)
      expect(result['x-rq4-h2-method']).to eq('GET')
      expect(result['x-rq4-h2-scheme']).to eq('https')
      expect(result['host']).to eq('example.com')
      expect(result['x-rq4-h2-path']).to eq('/foo')
    end

    it 'handles mixed input' do
      text = <<~CURL
        *   Trying 1.2.3.4:443...
        * Connected to example.com (1.2.3.4) port 443
        * ALPN: offers h2,http/1.1
        > GET / HTTP/2
        > Host: example.com
        > User-Agent: curl/8.7.1
        > Accept: */*
        >
        < HTTP/2 200
        < content-type: text/html
      CURL
      result = described_class.parse(text)
      expect(result['User-Agent']).to eq('curl/8.7.1')
      expect(result['Accept']).to eq('*/*')
      expect(result['Host']).to eq('example.com')
      expect(result).not_to have_key('content-type')
    end
  end
end
