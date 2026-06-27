# frozen_string_literal: true

require 'json'
require 'redis'

module Rq4
  module S
    class RedisStore
      DEFAULT_PREFIX = 'rq4s:'

      def initialize(redis, prefix: DEFAULT_PREFIX)
        @redis = redis
        @prefix = prefix
      end

      def get(session_id)
        raw = @redis.get(@prefix + hash_key(session_id))
        return nil if raw.nil?

        data = JSON.parse(raw)
        SessionState.new(
          clean: data['clean'],
          count: data['count'],
          flagged_at: data['flagged_at']
        )
      end

      def put(session_id, state, ttl_seconds)
        @redis.set(@prefix + hash_key(session_id), JSON.dump(state.to_h), ex: ttl_seconds)
        nil
      end

      private

      # djb2 — port of the TypeScript `hashKey` in src/rq4s.ts.
      # Ruby integers are arbitrary-precision, so the JS `h >>> 0` (unsigned
      # 32-bit coerce) is emulated with `h & 0xFFFFFFFF`.
      def hash_key(input)
        h = 5381
        input.each_char do |c|
          h = (((h << 5) + h) + c.ord) & 0xFFFFFFFF
        end
        h.to_s(36)
      end
    end
  end
end
