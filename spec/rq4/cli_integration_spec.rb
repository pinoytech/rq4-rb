# frozen_string_literal: true

require 'spec_helper'
require 'open3'

RSpec.describe 'bin/rq4 integration' do
  let(:bin_path) { File.expand_path('../../bin/rq4', __dir__) }

  it 'prints the version' do
    out, err, status = Open3.capture3('bundle', 'exec', 'ruby', bin_path, 'version')
    expect(status.exitstatus).to eq(0), "stderr: #{err}"
    expect(out.strip).to eq('0.1.0')
  end

  it 'runs the test vectors and exits 0' do
    out, err, status = Open3.capture3('bundle', 'exec', 'ruby', bin_path, 'test')
    expect(status.exitstatus).to eq(0), "stderr: #{err}"
    expect(out).to include('9 passed, 0 failed')
  end

  it 'returns 1 for an unknown subcommand' do
    _out, err, status = Open3.capture3('bundle', 'exec', 'ruby', bin_path, 'bogus')
    expect(status.exitstatus).to eq(1), "stderr: #{err}"
  end

  it 'reads headers from stdin' do
    out, err, status = Open3.capture3('bundle', 'exec', 'ruby', bin_path, 'fingerprint', stdin_data: "user-agent: curl/8.7.1\n")
    expect(status.exitstatus).to eq(0), "stderr: #{err}"
    expect(out.strip).to match(/\A-{4}\z/)
  end
end
