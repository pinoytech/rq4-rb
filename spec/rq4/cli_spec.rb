# frozen_string_literal: true

require 'spec_helper'
require 'stringio'
require 'tempfile'
require 'rq4'
require 'rq4/cli'

RSpec.describe Rq4::Cli::CliRunner do
  describe 'subcommand dispatch' do
    it 'prints the version for `version`' do
      expect { described_class.run(['version']) }.to output("0.1.0\n").to_stdout
    end

    it 'returns 0 for `version`' do
      expect(described_class.run(['version'])).to eq(0)
    end

    it 'runs the test vectors and returns 0 when all pass' do
      expect { described_class.run(['test']) }.to output(/passed/).to_stdout
      expect(described_class.run(['test'])).to eq(0)
    end

    it 'returns 1 for an unknown subcommand' do
      expect { described_class.run(['bogus']) }.to output(/Unknown command/).to_stderr
      expect(described_class.run(['bogus'])).to eq(1)
    end

    it 'prints usage and returns 0 for no args' do
      expect(described_class.run([])).to eq(0)
    end
  end

  describe 'fingerprint subcommand' do
    it 'computes a fingerprint from stdin (flat header format)' do
      $stdin = StringIO.new("sec-fetch-mode: navigate\nsec-fetch-dest: document\nuser-agent: curl/8.7.1\n")
      expect { described_class.run(['fingerprint']) }.to output(/\A[vx-]{4}\n\z/).to_stdout
    ensure
      $stdin = STDIN
    end

    it 'reads from --from-file' do
      Tempfile.create do |f|
        f.write("sec-fetch-mode: navigate\nsec-fetch-dest: document\n")
        f.flush
        expect { described_class.run(['fingerprint', '--from-file', f.path]) }
          .to output(/\A[vx-]{4}\n\z/).to_stdout
      end
    end

    it 'honors --method and --has-body' do
      $stdin = StringIO.new("sec-fetch-mode: navigate\nsec-fetch-dest: document\n")
      expect { described_class.run(['fingerprint', '--method', 'POST', '--has-body']) }
        .to output(/\A[vx-]{4}\n\z/).to_stdout
    ensure
      $stdin = STDIN
    end
  end
end
