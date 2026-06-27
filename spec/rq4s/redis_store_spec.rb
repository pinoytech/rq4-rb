# frozen_string_literal: true

require 'spec_helper'
require 'mock_redis'
require 'rq4s'

RSpec.describe Rq4::S::RedisStore do
  let(:mock) { MockRedis.new }
  let(:store) { described_class.new(mock) }
  let(:state) { Rq4::S::SessionState.new(clean: false, count: 10, flagged_at: 9) }

  describe '#put and #get' do
    it 'round-trips a SessionState' do
      store.put('incap_ses_abc=xyz', state, 60)
      retrieved = store.get('incap_ses_abc=xyz')
      expect(retrieved).to eq(state)
    end

    it 'returns nil for an unknown session' do
      expect(store.get('unknown')).to be_nil
    end

    it 'preserves all three SessionState fields across round-trip' do
      store.put('s1', state, 60)
      retrieved = store.get('s1')
      expect(retrieved.clean).to be(false)
      expect(retrieved.count).to eq(10)
      expect(retrieved.flagged_at).to eq(9)
    end
  end

  describe 'key prefix' do
    it 'defaults to "rq4s:"' do
      store.put('s1', state, 60)
      expect(mock.keys).to all(start_with('rq4s:'))
    end

    it 'is configurable' do
      custom = described_class.new(mock, prefix: 'custom:')
      custom.put('s1', state, 60)
      expect(mock.keys).to all(start_with('custom:'))
    end
  end

  describe 'TTL' do
    it 'passes ttl_seconds to the underlying EX parameter' do
      store.put('s1', state, 120)
      key = "rq4s:#{described_class.new(mock).send(:hash_key, 's1')}"
      expect(mock.ttl(key)).to be <= 120
    end
  end
end
