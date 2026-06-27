# frozen_string_literal: true

module Rq4
  module S
    class MemoryStore
      def initialize
        @map = {}
        @mutex = Mutex.new
      end

      def get(session_id)
        @mutex.synchronize do
          entry = @map[session_id]
          return nil if entry.nil?

          if monotonic_now > entry[:expires_at]
            @map.delete(session_id)
            return nil
          end

          entry[:state]
        end
      end

      def put(session_id, state, ttl_seconds)
        @mutex.synchronize do
          @map[session_id] = {
            state: state,
            expires_at: monotonic_now + (ttl_seconds * 1000)
          }
        end
        nil
      end

      def size
        @mutex.synchronize { @map.size }
      end

      def clear!
        @mutex.synchronize { @map.clear }
      end

      private

      def monotonic_now
        Process.clock_gettime(Process::CLOCK_MONOTONIC, :millisecond)
      end
    end
  end
end
