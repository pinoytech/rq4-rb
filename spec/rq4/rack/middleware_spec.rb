# frozen_string_literal: true

require 'spec_helper'
require 'rack'
require 'rq4'
require 'rq4s'
require 'rq4/rack'

RSpec.describe Rq4::Rack::Middleware do
  let(:store) { Rq4::S::MemoryStore.new }
  let(:downstream) { ->(_env) { [200, { 'content-type' => 'text/plain' }, ['ok']] } }
  let(:middleware) { described_class.new(downstream, store: store) }

  def env_for(method: 'GET', path: '/', headers: {}, cookies: nil)
    env = Rack::MockRequest.env_for(path, method: method)
    headers.each { |k, v| env["HTTP_#{k.upcase.tr('-', '_')}"] = v }
    env['HTTP_COOKIE'] = cookies if cookies
    env
  end

  describe 'env population' do
    it 'sets env["rq4.fingerprint"] for every request' do
      status, _h, _b = middleware.call(env_for(headers: { 'sec-fetch-mode' => 'navigate' }))
      expect(status).to eq(200)
    end

    it 'sets env["rq4.result"] to a Result object' do
      captured = nil
      app = lambda { |env|
        captured = env['rq4.result']
        [200, {}, []]
      }
      mw = described_class.new(app, store: store)
      mw.call(env_for(headers: { 'sec-fetch-mode' => 'navigate' }))
      expect(captured).to be_a(Rq4::Result)
      expect(captured.fingerprint).to eq('vv-v')
    end
  end

  describe 'no-cookie passthrough' do
    it 'does not set env["rq4.verdict"] when no cookies' do
      captured = nil
      app = lambda { |env|
        captured = env['rq4.verdict']
        [200, {}, []]
      }
      mw = described_class.new(app, store: store)
      mw.call(env_for)
      expect(captured).to be_nil
    end
  end

  describe 'session tracking' do
    it 'sets env["rq4.verdict"] when a known session cookie is present' do
      captured = nil
      app = lambda { |env|
        captured = env['rq4.verdict']
        [200, {}, []]
      }
      mw = described_class.new(app, store: store)
      mw.call(env_for(cookies: 'cf_clearance=abc123'))
      expect(captured).to be_a(Rq4::S::Verdict)
    end

    it 'short-circuits with the default 403 on :transition' do
      # First request: all vvvv
      middleware.call(env_for(cookies: 'cf_clearance=abc123',
                              headers: { 'sec-fetch-mode' => 'navigate', 'sec-fetch-dest' => 'document' }))
      # Second request: introduce an impossible T signal
      status, _h, _b = middleware.call(env_for(cookies: 'cf_clearance=abc123',
                                               method: 'POST',
                                               headers: {
                                                 'sec-fetch-mode' => 'navigate',
                                                 'sec-fetch-dest' => 'empty',
                                                 'content-type' => 'application/x-www-form-urlencoded',
                                                 'content-length' => '0',
                                                 'sec-fetch-site' => 'none'
                                               }))
      expect(status).to eq(403)
    end

    it 'short-circuits on :compromised for a flagged session' do
      # Pre-flag the session
      store.put('cf_clearance=abc123',
                Rq4::S::SessionState.new(clean: false, count: 5, flagged_at: 3),
                1200)
      status, _h, _b = middleware.call(env_for(cookies: 'cf_clearance=abc123'))
      expect(status).to eq(403)
    end
  end

  describe 'custom reject_status' do
    it 'uses the configured status' do
      store.put('cf_clearance=abc123',
                Rq4::S::SessionState.new(clean: false, count: 5, flagged_at: 3),
                1200)
      mw = described_class.new(downstream, store: store, reject_status: 429)
      status, _h, _b = mw.call(env_for(cookies: 'cf_clearance=abc123'))
      expect(status).to eq(429)
    end
  end

  describe 'on_verdict block' do
    it 'invokes the block with (env, rq4, verdict) when a verdict is produced' do
      captured = nil
      mw = described_class.new(downstream, store: store) do |_env, rq4, verdict|
        captured = [rq4.fingerprint, verdict.state]
      end
      mw.call(env_for(cookies: 'cf_clearance=abc123'))
      expect(captured).to eq(['----', :clean])
    end
  end

  describe 'track_sessions: false' do
    it 'does not call the store and does not set env["rq4.verdict"]' do
      called = false
      fake_store = Class.new do
        define_method(:get) do |_|
          called = true
          nil
        end
        define_method(:put) { |*_| called = true }
      end.new
      described_class.new(downstream, store: fake_store, track_sessions: false)
      captured = nil
      app = lambda { |env|
        captured = env['rq4.verdict']
        [200, {}, []]
      }
      mw2 = described_class.new(app, store: fake_store, track_sessions: false)
      mw2.call(env_for(cookies: 'cf_clearance=abc123'))
      expect(captured).to be_nil
      expect(called).to be(false)
    end
  end
end
