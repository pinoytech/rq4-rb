# frozen_string_literal: true

module Rq4
  module RequestAdapter
    module_function

    def from_rack_env(env)
      headers = env.each_with_object({}) do |(k, v), h|
        case k
        when 'CONTENT_TYPE'
          h['content-type'] = v
        when 'CONTENT_LENGTH'
          h['content-length'] = v
        when /\AHTTP_/
          name = k.sub(/\AHTTP_/, '').split('_').map(&:downcase).join('-')
          h[name] = v
        end
      end

      method = env['REQUEST_METHOD'] || 'GET'
      has_body = headers['content-length'].to_i.positive? ||
                 !headers['transfer-encoding'].nil? ||
                 %w[POST PUT PATCH].include?(method)

      Input.build(method: method, headers: headers, has_body: has_body)
    end

    def from_headers(headers, method:, has_body: false)
      Input.build(method: method, headers: headers, has_body: has_body)
    end
  end
end
