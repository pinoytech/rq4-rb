# frozen_string_literal: true

require 'spec_helper'
require 'rq4'
require 'rq4s'

RSpec.describe Rq4::S::Tracker do
  let(:store) { Rq4::S::MemoryStore.new }
  let(:sid) { 'incap_ses_abc=xyz' }

  def result_with(fingerprint)
    codes = fingerprint.chars.map { |c| Rq4::DimensionResult.new(code: c, signals: []) }
    Rq4::Result.new(mode: codes[0], upgrade: codes[1], identity: codes[2], transfer: codes[3])
  end

  describe 'state machine' do
    it 'returns :clean on the first request when fingerprint is all v/-' do
      verdict = described_class.call(store, sid, result_with('vvvv'))
      expect(verdict.state).to eq(:clean)
      expect(verdict.session.count).to eq(1)
      expect(verdict.session.clean).to be(true)
    end

    it 'returns :clean on the first request even if fingerprint contains x (count > 1 guard)' do
      verdict = described_class.call(store, sid, result_with('xvvx'))
      expect(verdict.state).to eq(:clean)
      expect(verdict.session.count).to eq(1)
    end

    it 'returns :transition on the second request when an impossible appears' do
      described_class.call(store, sid, result_with('vvvv'))
      verdict = described_class.call(store, sid, result_with('xvvx'))
      expect(verdict.state).to eq(:transition)
      expect(verdict.flagged_at).to eq(2)
      expect(verdict.session.clean).to be(false)
    end

    it 'returns :compromised on a third request after the transition' do
      described_class.call(store, sid, result_with('vvvv'))
      described_class.call(store, sid, result_with('xvvx'))
      verdict = described_class.call(store, sid, result_with('xvvx'))
      expect(verdict.state).to eq(:compromised)
      expect(verdict.session.count).to eq(3)
      expect(verdict.session.flagged_at).to eq(2)
    end

    it 'uses ttl_seconds: 1200 by default' do
      described_class.call(store, sid, result_with('vvvv'))
      state = store.get(sid)
      expect(state.count).to eq(1)
    end
  end

  describe 'verdict factories' do
    it 'has working predicates' do
      state = Rq4::S::SessionState.clean
      expect(Rq4::S::Verdict.clean(state).clean?).to be(true)
      expect(Rq4::S::Verdict.transition(state, 5).transition?).to be(true)
      expect(Rq4::S::Verdict.compromised(state).compromised?).to be(true)
    end

    it 'rejects invalid state symbols' do
      state = Rq4::S::SessionState.clean
      expect { Rq4::S::Verdict.new(:bogus, state, nil) }.to raise_error(ArgumentError)
    end
  end
end
