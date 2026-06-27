# frozen_string_literal: true

require 'spec_helper'
require 'rq4'

RSpec.describe Rq4::Evaluator, '.transfer' do
  def input(headers, method: 'GET', has_body: false)
    Rq4::Input.build(method: method, headers: headers, has_body: has_body)
  end

  it 'is indeterminate when neither mode nor content-type is present' do
    expect(described_class.transfer(input({})).code).to eq('-')
  end

  it 'is impossible on empty form-urlencoded with site=none' do
    result = described_class.transfer(input({ 'content-type' => 'application/x-www-form-urlencoded',
                                              'content-length' => '0',
                                              'sec-fetch-site' => 'none' }))
    expect(result.signals).to include('empty_form_urlencoded_site_none')
  end

  it 'is impossible on html accept with cors mode' do
    result = described_class.transfer(input({ 'sec-fetch-mode' => 'cors',
                                              'accept' => 'text/html,application/xhtml+xml' }))
    expect(result.signals).to include('html_accept_on_cors')
  end

  it 'fires html_accept_on_cors on html accept with cors mode' do
    result = described_class.transfer(input({ 'sec-fetch-mode' => 'cors',
                                              'accept' => 'text/html,application/xhtml+xml',
                                              'sec-ch-ua' => '"Chromium";v="136"' },
                                            has_body: true))
    expect(result.signals).to include('html_accept_on_cors')
  end
end
