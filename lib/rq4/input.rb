# frozen_string_literal: true

module Rq4
  Input = Data.define(:method, :headers, :has_body) do
    def self.build(method:, headers:, has_body: false)
      normalized = headers.each_with_object({}) do |(k, v), h|
        h[k.to_s.downcase] = v.to_s.freeze
      end.freeze
      new(method.to_s.upcase, normalized, has_body)
    end
  end
end
