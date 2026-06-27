# frozen_string_literal: true

module Rq4
  module S
    module Tracker
      DEFAULT_TTL_SECONDS = 1200

      module_function

      def call(store, session_id, result, ttl_seconds: DEFAULT_TTL_SECONDS)
        prior = store.get(session_id) || SessionState.clean
        state = SessionState.new(
          clean: prior.clean,
          count: prior.count + 1,
          flagged_at: prior.flagged_at
        )

        has_impossible = result.fingerprint.include?('x')

        if has_impossible && state.clean && state.count > 1
          state = SessionState.new(clean: false, count: state.count, flagged_at: state.count)
          store.put(session_id, state, ttl_seconds)
          return Verdict.transition(state, state.count)
        end

        unless state.clean
          store.put(session_id, state, ttl_seconds)
          return Verdict.compromised(state)
        end

        store.put(session_id, state, ttl_seconds)
        Verdict.clean(state)
      end
    end
  end
end
