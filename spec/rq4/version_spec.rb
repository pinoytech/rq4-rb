# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Rq4 do
  describe 'VERSION' do
    it 'is 0.1.0' do
      expect(Rq4::VERSION).to eq('0.1.0')
    end
  end
end
