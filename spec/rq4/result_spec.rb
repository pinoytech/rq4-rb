# frozen_string_literal: true

require 'spec_helper'
require 'rq4'

RSpec.describe Rq4::Result do
  let(:m) { Rq4::DimensionResult.new(code: 'v', signals: []) }
  let(:u) { Rq4::DimensionResult.new(code: 'x', signals: ['foo']) }
  let(:i) { Rq4::DimensionResult.new(code: '-', signals: []) }
  let(:t) { Rq4::DimensionResult.new(code: 'v', signals: []) }

  describe '#fingerprint' do
    it 'concatenates the four dimension codes in order' do
      result = described_class.new(mode: m, upgrade: u, identity: i, transfer: t)
      expect(result.fingerprint).to eq('vx-v')
    end
  end

  describe '#dimensions' do
    it 'returns a hash keyed by dimension name' do
      result = described_class.new(mode: m, upgrade: u, identity: i, transfer: t)
      expect(result.dimensions).to eq(mode: m, upgrade: u, identity: i, transfer: t)
    end
  end
end

RSpec.describe Rq4::DimensionResult do
  it 'exposes VALID_CODES' do
    expect(Rq4::DimensionResult::VALID_CODES).to eq(%w[v x -])
  end
end
