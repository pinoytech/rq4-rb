# frozen_string_literal: true

module Rq4
  module Rack
    # Helper mixin for Sinatra/Roda-style request handlers. Exposes
    # `rq4_fingerprint` and `rq4_verdict` on the request when the
    # middleware has been inserted upstream.
    module Helper
      def rq4_fingerprint
        request.env['rq4.fingerprint']
      end

      def rq4_result
        request.env['rq4.result']
      end

      def rq4_verdict
        request.env['rq4.verdict']
      end

      def rq4_blocked?
        verdict = rq4_verdict
        return false if verdict.nil?

        %i[transition compromised].include?(verdict.state)
      end
    end
  end
end
