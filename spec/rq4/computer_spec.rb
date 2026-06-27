# frozen_string_literal: true

require 'spec_helper'
require 'rq4'

RSpec.describe Rq4::Computer do
  describe '.call' do
    it 'returns a Result with all four dimensions populated' do
      input = Rq4::Input.build(
        method: 'GET',
        headers: { 'sec-fetch-mode' => 'navigate', 'sec-fetch-dest' => 'document' }
      )
      result = described_class.call(input)
      expect(result.mode.code).to eq('v')
      expect(result.upgrade.code).to eq('v')
      expect(result.identity.code).to eq('-')
      expect(result.transfer.code).to eq('v')
      expect(result.fingerprint).to eq('vv-v')
    end
  end
end
