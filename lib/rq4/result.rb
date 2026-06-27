# frozen_string_literal: true

module Rq4
  DimensionResult = Data.define(:code, :signals) do
    def initialize(code:, signals:)
      raise ArgumentError, "invalid dimension code: #{code.inspect}" unless self.class::VALID_CODES.include?(code)

      super(code: code, signals: signals.map(&:freeze).freeze)
    end
  end
  DimensionResult::VALID_CODES = %w[v x -].freeze

  Result = Data.define(:mode, :upgrade, :identity, :transfer) do
    def fingerprint
      "#{mode.code}#{upgrade.code}#{identity.code}#{transfer.code}"
    end

    def dimensions
      { mode: mode, upgrade: upgrade, identity: identity, transfer: transfer }.freeze
    end
  end
end
