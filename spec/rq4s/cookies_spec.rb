# frozen_string_literal: true

require 'spec_helper'
require 'rq4s'

RSpec.describe Rq4::S::Cookies do
  describe '.get_session_id' do
    it 'returns nil for nil input' do
      expect(described_class.get_session_id(nil)).to be_nil
    end

    it 'returns nil for empty string' do
      expect(described_class.get_session_id('')).to be_nil
    end

    it 'returns nil when no cookies are present' do
      expect(described_class.get_session_id('; ; ')).to be_nil
    end

    it 'returns the cookie value for a Cloudflare cf_clearance' do
      expect(described_class.get_session_id('cf_clearance=abc123')).to eq('cf_clearance=abc123')
    end

    it 'returns the cookie value for an Imperva incap_ses' do
      expect(described_class.get_session_id('incap_ses_abc=xyz')).to eq('incap_ses_abc=xyz')
    end

    it 'returns a sorted composite when multiple known cookies are present' do
      header = 'visid_incap=foo; incap_ses_abc=xyz'
      result = described_class.get_session_id(header)
      expect(result).to eq('incap_ses_abc=xyz|visid_incap=foo')
    end

    it 'falls back to the first cookie when no known cookies match' do
      header = 'tracker=abc; session=xyz'
      expect(described_class.get_session_id(header)).to eq('tracker=abc')
    end

    it 'matches prefix-style cookie names (e.g. incap_ses_*)' do
      expect(described_class.get_session_id('incap_ses_9876543=val')).to eq('incap_ses_9876543=val')
    end
  end

  describe '.parse_cookies' do
    it 'parses name=value pairs separated by semicolons' do
      out = described_class.parse_cookies('a=1; b=2; c=3')
      expect(out).to eq('a' => '1', 'b' => '2', 'c' => '3')
    end

    it 'trims surrounding whitespace' do
      out = described_class.parse_cookies('  a = 1 ; b=  2  ')
      expect(out).to eq('a' => '1', 'b' => '2')
    end

    it 'skips empty parts' do
      out = described_class.parse_cookies('a=1;; ;b=2')
      expect(out).to eq('a' => '1', 'b' => '2')
    end

    it 'skips malformed (no equals) parts' do
      out = described_class.parse_cookies('a=1; malformed; b=2')
      expect(out).to eq('a' => '1', 'b' => '2')
    end
  end
end
