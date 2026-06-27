# frozen_string_literal: true

require_relative 'rq4s/state'
require_relative 'rq4s/cookies'
require_relative 'rq4s/memory_store'
require_relative 'rq4s/tracker'

module Rq4
  module S
    autoload :RedisStore, 'rq4s/redis_store'

    module_function

    def get_session_id(cookie_header) = Cookies.get_session_id(cookie_header)

    def track_session(store, session_id, result, ttl_seconds: 1200)
      Tracker.call(store, session_id, result, ttl_seconds: ttl_seconds)
    end
  end
end
