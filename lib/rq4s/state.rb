# frozen_string_literal: true

module Rq4
  module S
    SessionState = Data.define(:clean, :count, :flagged_at) do
      def self.clean(count: 0)
        new(clean: true, count: count, flagged_at: nil)
      end
    end

    class Verdict
      STATES = %i[clean transition compromised].freeze

      attr_reader :state, :session, :flagged_at

      def self.clean(session)
        new(:clean, session, nil)
      end

      def self.transition(session, flagged_at)
        new(:transition, session, flagged_at)
      end

      def self.compromised(session)
        new(:compromised, session, nil)
      end

      def initialize(state, session, flagged_at)
        raise ArgumentError, "invalid state: #{state}" unless STATES.include?(state)

        @state = state
        @session = session
        @flagged_at = flagged_at
      end

      def compromised?
        state == :compromised
      end

      def transition?
        state == :transition
      end

      def clean?
        state == :clean
      end
    end
  end
end
