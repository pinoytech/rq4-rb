# frozen_string_literal: true

require 'spec_helper'
require 'rack'
require 'rq4'
require 'rq4s'
require 'rq4/rack'

RSpec.describe 'Rq4::Rack::Middleware end-to-end with MemoryStore' do
  let(:store) { Rq4::S::MemoryStore.new }
  let(:downstream) { ->(_env) { [200, { 'content-type' => 'text/plain' }, ['ok']] } }
  let(:middleware) { Rq4::Rack::Middleware.new(downstream, store: store) }

  def env_for(method: 'GET', path: '/', headers: {}, cookies: nil)
    env = Rack::MockRequest.env_for(path, method: method)
    headers.each { |k, v| env["HTTP_#{k.upcase.tr('-', '_')}"] = v }
    env['HTTP_COOKIE'] = cookies if cookies
    env
  end

  it 'lets a clean session through multiple requests' do
    3.times do
      status, _h, _b = middleware.call(env_for(cookies: 'cf_clearance=abc123',
                                               headers: { 'sec-fetch-mode' => 'navigate',
                                                          'sec-fetch-dest' => 'document' }))
      expect(status).to eq(200)
    end
  end

  it 'blocks the first bot request after cookie handoff' do
    # Browser session: 2 clean requests
    2.times do
      middleware.call(env_for(cookies: 'cf_clearance=abc123',
                              headers: { 'sec-fetch-mode' => 'navigate', 'sec-fetch-dest' => 'document' }))
    end

    # First bot request: impossible fingerprint
    status, _h, _b = middleware.call(env_for(cookies: 'cf_clearance=abc123',
                                             method: 'POST',
                                             headers: { 'sec-fetch-mode' => 'navigate',
                                                        'sec-fetch-dest' => 'empty',
                                                        'content-type' => 'application/x-www-form-urlencoded',
                                                        'content-length' => '0',
                                                        'sec-fetch-site' => 'none' }))
    expect(status).to eq(403)
  end

  it 'continues to block subsequent bot requests' do
    2.times do
      middleware.call(env_for(cookies: 'cf_clearance=abc123',
                              headers: { 'sec-fetch-mode' => 'navigate', 'sec-fetch-dest' => 'document' }))
    end
    3.times do
      status, _h, _b = middleware.call(env_for(cookies: 'cf_clearance=abc123',
                                               method: 'POST',
                                               headers: { 'sec-fetch-mode' => 'navigate',
                                                          'sec-fetch-dest' => 'empty',
                                                          'content-type' => 'application/x-www-form-urlencoded',
                                                          'content-length' => '0',
                                                          'sec-fetch-site' => 'none' }))
      expect(status).to eq(403)
    end
  end
end
