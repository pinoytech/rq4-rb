# frozen_string_literal: true

require 'spec_helper'
require 'rq4'

RSpec.describe Rq4::Evaluator, '.mode' do
  def input(headers, method: 'GET', has_body: false)
    Rq4::Input.build(method: method, headers: headers, has_body: has_body)
  end

  context 'when sec-fetch-mode is absent' do
    it 'is indeterminate' do
      result = described_class.mode(input({}))
      expect(result.code).to eq('-')
    end
  end

  context 'valid mode+dest pairs' do
    {
      'navigate+document' => %w[navigate document],
      'cors+empty' => %w[cors empty],
      'same-origin+script' => %w[same-origin script],
      'no-cors+image' => %w[no-cors image],
      'websocket+empty' => %w[websocket empty]
    }.each do |name, (mode, dest)|
      it "accepts #{name}" do
        result = described_class.mode(input({ 'sec-fetch-mode' => mode, 'sec-fetch-dest' => dest }))
        expect(result.code).to eq('v')
      end
    end
  end

  context 'invalid mode+dest pairs' do
    it 'flags navigate+empty' do
      result = described_class.mode(input({ 'sec-fetch-mode' => 'navigate', 'sec-fetch-dest' => 'empty' }))
      expect(result.code).to eq('x')
      expect(result.signals).to include('navigate_dest_empty')
    end

    it 'flags cors+document' do
      result = described_class.mode(input({ 'sec-fetch-mode' => 'cors', 'sec-fetch-dest' => 'document' }))
      expect(result.code).to eq('x')
      expect(result.signals).to include('mode_dest_invalid: cors+document')
    end
  end

  context 'navigate + POST + empty' do
    it 'fires the navigate_dest_empty signal' do
      result = described_class.mode(
        input({ 'sec-fetch-mode' => 'navigate', 'sec-fetch-dest' => 'empty' }, method: 'POST')
      )
      expect(result.signals).to include('navigate_dest_empty')
    end
  end
end
