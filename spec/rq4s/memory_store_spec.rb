# frozen_string_literal: true

require 'spec_helper'
require 'rq4s'

RSpec.describe Rq4::S::MemoryStore do
  let(:store) { described_class.new }
  let(:state) { Rq4::S::SessionState.new(clean: true, count: 1, flagged_at: nil) }

  describe '#put and #get' do
    it 'round-trips a state' do
      store.put('s1', state, 60)
      expect(store.get('s1')).to eq(state)
    end

    it 'returns nil for an unknown session' do
      expect(store.get('unknown')).to be_nil
    end

    it 'expires after ttl_seconds' do
      store.put('s1', state, 0) # 0 second TTL = immediate expiry
      sleep 0.05
      expect(store.get('s1')).to be_nil
    end
  end

  describe 'thread safety' do
    it 'handles concurrent put/get without raising' do
      threads = 10.times.map do |i|
        Thread.new do
          50.times do |j|
            sid = "s#{i}-#{j}"
            store.put(sid, state, 60)
            store.get(sid)
          end
        end
      end
      threads.each(&:join)
      expect(store.size).to eq(500)
    end
  end
end
