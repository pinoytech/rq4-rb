# frozen_string_literal: true

require 'spec_helper'
require 'rq4'

RSpec.describe Rq4::Evaluator, '.upgrade' do
  def input(headers, method: 'GET', has_body: false)
    Rq4::Input.build(method: method, headers: headers, has_body: has_body)
  end

  it 'is indeterminate when sec-fetch-mode is absent' do
    expect(described_class.upgrade(input({})).code).to eq('-')
  end

  it 'is valid when neither UIR nor user is present' do
    result = described_class.upgrade(input({ 'sec-fetch-mode' => 'cors' }))
    expect(result.code).to eq('v')
  end

  it 'is valid when UIR is present on a navigate request' do
    result = described_class.upgrade(input({ 'sec-fetch-mode' => 'navigate',
                                             'upgrade-insecure-requests' => '1' }))
    expect(result.code).to eq('v')
  end

  it 'is impossible when UIR is present on a cors request' do
    result = described_class.upgrade(input({ 'sec-fetch-mode' => 'cors',
                                             'upgrade-insecure-requests' => '1' }))
    expect(result.code).to eq('x')
    expect(result.signals).to include('uir_on_cors')
  end

  it 'is impossible when UIR is present on a same-origin request' do
    result = described_class.upgrade(input({ 'sec-fetch-mode' => 'same-origin',
                                             'upgrade-insecure-requests' => '1' }))
    expect(result.signals).to include('uir_on_same-origin')
  end

  it 'is impossible when UIR is present on a no-cors request' do
    result = described_class.upgrade(input({ 'sec-fetch-mode' => 'no-cors',
                                             'upgrade-insecure-requests' => '1' }))
    expect(result.signals).to include('uir_on_no-cors')
  end

  it 'is impossible when Sec-Fetch-User is present on a cors request' do
    result = described_class.upgrade(input({ 'sec-fetch-mode' => 'cors',
                                             'sec-fetch-user' => '?1' }))
    expect(result.signals).to include('fetch_user_on_cors')
  end
end
