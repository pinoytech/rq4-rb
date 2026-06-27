# frozen_string_literal: true

require 'spec_helper'
require 'rq4'
require 'rq4s'
require 'rq4/rack'

RSpec.describe Rq4::Rack::Helper do
  let(:fake_request) { double('request', env: env) }
  let(:env) { {} }
  let(:helper_class) do
    Class.new do
      include Rq4::Rack::Helper

      attr_reader :request
      attr_writer :request
    end
  end

  let(:helper) { helper_class.new }

  before { helper.request = fake_request }

  describe '#rq4_fingerprint' do
    it 'reads env["rq4.fingerprint"]' do
      env['rq4.fingerprint'] = 'xvvx'
      expect(helper.rq4_fingerprint).to eq('xvvx')
    end

    it 'returns nil when the middleware did not run' do
      expect(helper.rq4_fingerprint).to be_nil
    end
  end

  describe '#rq4_blocked?' do
    it 'is true when verdict state is :transition' do
      state = Rq4::S::SessionState.clean
      env['rq4.verdict'] = Rq4::S::Verdict.transition(state, 5)
      expect(helper.rq4_blocked?).to be(true)
    end

    it 'is true when verdict state is :compromised' do
      state = Rq4::S::SessionState.clean
      env['rq4.verdict'] = Rq4::S::Verdict.compromised(state)
      expect(helper.rq4_blocked?).to be(true)
    end

    it 'is false when verdict is :clean' do
      state = Rq4::S::SessionState.clean
      env['rq4.verdict'] = Rq4::S::Verdict.clean(state)
      expect(helper.rq4_blocked?).to be(false)
    end

    it 'is false when no verdict is set' do
      expect(helper.rq4_blocked?).to be(false)
    end
  end
end
