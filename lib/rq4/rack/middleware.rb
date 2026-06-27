# frozen_string_literal: true

require 'rack'
require 'rq4'
require 'rq4s'

module Rq4
  module Rack
    class Middleware
      DEFAULT_REJECT_STATUS = 403

      def initialize(app, store:, reject_status: DEFAULT_REJECT_STATUS, track_sessions: true, &on_verdict)
        @app = app
        @store = store
        @reject_status = reject_status
        @track_sessions = track_sessions
        @on_verdict = on_verdict
      end

      def call(env)
        input = Rq4.from_rack_env(env)
        rq4 = Rq4.compute(input)
        env['rq4.fingerprint'] = rq4.fingerprint
        env['rq4.result'] = rq4

        if @track_sessions && (sid = Rq4::S.get_session_id(env['HTTP_COOKIE']))
          verdict = Rq4::S.track_session(@store, sid, rq4)
          env['rq4.verdict'] = verdict
          @on_verdict&.call(env, rq4, verdict)
          return [@reject_status, { 'content-type' => 'text/plain' }, ['Forbidden']] if %i[transition compromised].include?(verdict.state)
        end

        @app.call(env)
      end
    end
  end
end
