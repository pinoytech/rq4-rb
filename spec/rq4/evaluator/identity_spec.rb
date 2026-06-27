# frozen_string_literal: true

require 'spec_helper'
require 'rq4'

RSpec.describe Rq4::Evaluator, '.identity' do
  def input(headers, method: 'GET', has_body: false)
    Rq4::Input.build(method: method, headers: headers, has_body: has_body)
  end

  it 'is indeterminate when no Client Hints are present' do
    expect(described_class.identity(input({ 'user-agent' => 'curl/8.7.1' })).code).to eq('-')
  end

  it 'flags Firefox UA with Client Hints' do
    result = described_class.identity(input({ 'user-agent' => 'Mozilla/5.0 Firefox/137.0',
                                              'sec-ch-ua' => '"Chromium";v="136"' }))
    expect(result.signals).to include('client_hints_with_firefox')
  end

  it 'flags Safari UA with Client Hints' do
    result = described_class.identity(input({ 'user-agent' => 'Mozilla/5.0 Safari/537.36',
                                              'sec-ch-ua' => '"Chromium";v="136"' }))
    expect(result.signals).to include('client_hints_with_safari')
  end

  it 'flags platform Windows with macOS UA' do
    result = described_class.identity(input({ 'user-agent' => 'Mozilla/5.0 (Macintosh)',
                                              'sec-ch-ua-platform' => '"Windows"' }))
    expect(result.signals).to include('platform_windows_ua_mac')
  end

  it 'flags platform macOS with Windows NT UA' do
    result = described_class.identity(input({ 'user-agent' => 'Mozilla/5.0 (Windows NT 10.0)',
                                              'sec-ch-ua-platform' => '"macOS"' }))
    expect(result.signals).to include('platform_mac_ua_windows')
  end

  it 'flags mobile hint on desktop UA' do
    result = described_class.identity(input({ 'user-agent' => 'Mozilla/5.0 (Windows NT 10.0)',
                                              'sec-ch-ua-mobile' => '?1' }))
    expect(result.signals).to include('mobile_hint_desktop_ua')
  end

  it 'flags full client hints without Accept-Language' do
    result = described_class.identity(input({ 'sec-ch-ua' => '"Chromium";v="136"',
                                              'sec-ch-ua-platform' => '"Windows"',
                                              'sec-ch-ua-mobile' => '?0' }))
    expect(result.signals).to include('full_client_hints_no_accept_language')
  end
end
