# frozen_string_literal: true

module Rq4
  module Computer
    module_function

    def call(input)
      headers = input.headers.each_with_object({}) { |(k, v), h| h[k.to_s.downcase] = v.to_s }
      method = input.method.to_s.upcase
      has_body = input.has_body
      normalized = Rq4::Input.new(method, headers, has_body)
      Result.new(
        mode: Evaluator.mode(normalized),
        upgrade: Evaluator.upgrade(normalized),
        identity: Evaluator.identity(normalized),
        transfer: Evaluator.transfer(normalized)
      )
    end
  end
end
