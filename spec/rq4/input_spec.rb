# frozen_string_literal: true

require 'spec_helper'
require 'rq4'

RSpec.describe Rq4::Input do
  describe '.build' do
    it 'normalizes header keys to lowercase' do
      input = described_class.build(method: 'GET', headers: { 'Sec-Fetch-Mode' => 'cors' })
      expect(input.headers).to eq('sec-fetch-mode' => 'cors')
    end

    it 'uppercases the method' do
      input = described_class.build(method: 'post', headers: {})
      expect(input.method).to eq('POST')
    end

    it 'defaults has_body to false' do
      input = described_class.build(method: 'GET', headers: {})
      expect(input.has_body).to be(false)
    end

    it 'is immutable' do
      input = described_class.build(method: 'GET', headers: {})
      expect(input).to be_frozen
    end
  end
end
