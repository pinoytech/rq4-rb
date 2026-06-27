# frozen_string_literal: true

module Rq4
  module TestVectors
    VECTORS = [
      {
        name: 'chrome_navigation_get',
        input: {
          method: 'GET',
          headers: {
            'sec-fetch-mode' => 'navigate',
            'sec-fetch-dest' => 'document',
            'sec-fetch-site' => 'none',
            'sec-fetch-user' => '?1',
            'upgrade-insecure-requests' => '1',
            'accept' => 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'accept-language' => 'en-US,en;q=0.9',
            'user-agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36',
            'sec-ch-ua' => '"Chromium";v="146", "Google Chrome";v="146"',
            'sec-ch-ua-platform' => '"Windows"',
            'sec-ch-ua-mobile' => '?0'
          },
          has_body: false
        },
        expected: 'vvvv'
      },
      {
        name: 'chrome_fetch_post',
        input: {
          method: 'POST',
          headers: {
            'sec-fetch-mode' => 'cors',
            'sec-fetch-dest' => 'empty',
            'sec-fetch-site' => 'same-origin',
            'accept' => '*/*',
            'accept-language' => 'en-US,en;q=0.9',
            'content-type' => 'application/json',
            'content-length' => '42',
            'user-agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36',
            'sec-ch-ua' => '"Chromium";v="146", "Google Chrome";v="146"',
            'sec-ch-ua-platform' => '"Windows"',
            'sec-ch-ua-mobile' => '?0'
          },
          has_body: true
        },
        expected: 'vvvv'
      },
      {
        name: 'chrome_form_post',
        input: {
          method: 'POST',
          headers: {
            'sec-fetch-mode' => 'navigate',
            'sec-fetch-dest' => 'document',
            'sec-fetch-site' => 'same-origin',
            'sec-fetch-user' => '?1',
            'upgrade-insecure-requests' => '1',
            'accept' => 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'accept-language' => 'en-US,en;q=0.9',
            'content-type' => 'application/x-www-form-urlencoded',
            'content-length' => '24',
            'user-agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36',
            'sec-ch-ua' => '"Chromium";v="146", "Google Chrome";v="146"',
            'sec-ch-ua-platform' => '"Windows"',
            'sec-ch-ua-mobile' => '?0'
          },
          has_body: true
        },
        expected: 'vvvv'
      },
      {
        name: 'firefox_navigation',
        input: {
          method: 'GET',
          headers: {
            'sec-fetch-mode' => 'navigate',
            'sec-fetch-dest' => 'document',
            'sec-fetch-site' => 'none',
            'sec-fetch-user' => '?1',
            'upgrade-insecure-requests' => '1',
            'accept' => 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'accept-language' => 'en-US,en;q=0.5',
            'user-agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:137.0) Gecko/20100101 Firefox/137.0'
          },
          has_body: false
        },
        expected: 'vv-v'
      },
      {
        name: 'impersonation_tool_navigate_post',
        input: {
          method: 'POST',
          headers: {
            'sec-fetch-mode' => 'navigate',
            'sec-fetch-dest' => 'empty',
            'sec-fetch-site' => 'none',
            'sec-fetch-user' => '?1',
            'upgrade-insecure-requests' => '1',
            'accept' => 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'accept-language' => 'en-US,en;q=0.9',
            'content-type' => 'application/x-www-form-urlencoded',
            'content-length' => '0',
            'user-agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/136.0.0.0 Safari/537.36',
            'sec-ch-ua' => '"Chromium";v="136", "Google Chrome";v="136"',
            'sec-ch-ua-platform' => '"Windows"',
            'sec-ch-ua-mobile' => '?0'
          },
          has_body: false
        },
        expected: 'xvvx'
      },
      {
        name: 'impersonation_tool_cors_mixed_headers',
        input: {
          method: 'POST',
          headers: {
            'sec-fetch-mode' => 'cors',
            'sec-fetch-dest' => 'empty',
            'sec-fetch-site' => 'same-origin',
            'sec-fetch-user' => '?1',
            'upgrade-insecure-requests' => '1',
            'accept' => 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'accept-language' => 'en-US,en;q=0.9',
            'content-type' => 'application/json',
            'content-length' => '42',
            'user-agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/136.0.0.0 Safari/537.36',
            'sec-ch-ua' => '"Chromium";v="136", "Google Chrome";v="136"',
            'sec-ch-ua-platform' => '"Windows"',
            'sec-ch-ua-mobile' => '?0'
          },
          has_body: true
        },
        expected: 'vxvx'
      },
      {
        name: 'python_requests_default',
        input: {
          method: 'GET',
          headers: {
            'user-agent' => 'python-requests/2.31.0',
            'accept' => '*/*',
            'accept-encoding' => 'gzip, deflate'
          },
          has_body: false
        },
        expected: '----'
      },
      {
        name: 'identity_mismatch_hints_firefox',
        input: {
          method: 'GET',
          headers: {
            'sec-fetch-mode' => 'navigate',
            'sec-fetch-dest' => 'document',
            'sec-fetch-site' => 'none',
            'sec-fetch-user' => '?1',
            'upgrade-insecure-requests' => '1',
            'accept' => 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'accept-language' => 'en-US,en;q=0.5',
            'user-agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:137.0) Gecko/20100101 Firefox/137.0',
            'sec-ch-ua' => '"Chromium";v="136", "Google Chrome";v="136"',
            'sec-ch-ua-platform' => '"Windows"',
            'sec-ch-ua-mobile' => '?0'
          },
          has_body: false
        },
        expected: 'vvxv'
      },
      {
        name: 'cli_tool_bare',
        input: {
          method: 'GET',
          headers: {
            'user-agent' => 'curl/8.7.1',
            'accept' => '*/*'
          },
          has_body: false
        },
        expected: '----'
      }
    ].freeze

    module_function

    def run
      results = VECTORS.map do |vector|
        input = Input.build(
          method: vector[:input][:method],
          headers: vector[:input][:headers],
          has_body: vector[:input][:has_body]
        )
        result = Computer.call(input)
        actual = result.fingerprint
        ok = actual == vector[:expected]

        signals = {
          mode: result.mode.signals,
          upgrade: result.upgrade.signals,
          identity: result.identity.signals,
          transfer: result.transfer.signals
        }

        {
          name: vector[:name],
          expected: vector[:expected],
          actual: actual,
          ok: ok,
          signals: signals
        }
      end

      passed = results.count { |r| r[:ok] }
      failed = results.count { |r| !r[:ok] }
      total = results.size

      { passed: passed, failed: failed, total: total, results: results }
    end
  end
end
