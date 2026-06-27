# frozen_string_literal: true

module Rq4
  module S
    module Cookies
      KNOWN_SESSION_COOKIES = [
        'incap_ses', 'visid_incap', 'nlbi',
        'cf_clearance', '__cf_bm',
        'TS01', 'BIGipServer',
        '_abck', 'bm_sz', 'bm_sv',
        'datadome',
        'ASP.NET_SessionId', 'JSESSIONID'
      ].freeze

      module_function

      def get_session_id(cookie_header)
        return nil if cookie_header.nil? || cookie_header.empty?

        cookies = parse_cookies(cookie_header)
        matched = []

        KNOWN_SESSION_COOKIES.each do |name|
          cookies.each do |cookie_name, value|
            matched << "#{cookie_name}=#{value}" if cookie_name.start_with?(name)
          end
        end

        return matched.sort.join('|') unless matched.empty?

        names = cookies.keys
        return nil if names.empty?

        "#{names[0]}=#{cookies[names[0]]}"
      end

      def parse_cookies(header)
        out = {}
        header.split(';').each do |part|
          trimmed = part.strip
          next if trimmed.empty?

          eq = trimmed.index('=')
          next if eq.nil? || eq.negative?

          name = trimmed[0...eq].strip
          value = trimmed[(eq + 1)..].strip
          out[name] = value
        end
        out
      end
    end
  end
end
