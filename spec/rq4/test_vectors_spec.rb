# frozen_string_literal: true

require 'spec_helper'
require 'rq4'

RSpec.describe 'RQ4 test vectors' do
  run = Rq4.run_test_vectors
  run[:results].each do |r|
    it "#{r[:name]} -> #{r[:expected]}" do
      expect(r[:ok]).to be true
    end
  end

  it 'all vectors pass' do
    expect(run[:passed]).to eq(run[:total])
    expect(run[:failed]).to eq(0)
  end
end
