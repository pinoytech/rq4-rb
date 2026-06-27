# frozen_string_literal: true

module Rq4
  module Cli
    # Parses `curl -v` output (typically captured via `2>&1`) into a hash of
    # request headers. Skips:
    #   - lines starting with `*` (curl info / connection / TLS noise)
    #   - lines starting with `<` (response headers)
    # Parses:
    #   - lines starting with `> Header: value` as request headers
    #   - HTTP/2 h2c-style pseudo-headers (`:method`, `:scheme`, `:authority`, `:path`)
    module CurlVerboseParser
      module_function

      def parse(text)
        headers = {}

        text.each_line do |raw|
          line = raw.chomp
          next if line.empty?
          next if line.start_with?('*')
          next if line.start_with?('<')

          if line.start_with?('> ')
            content = line[2..]
            eq = content.index(':')
            next if eq.nil?

            name = content[0...eq].strip
            value = content[(eq + 1)..].strip
            next if name.empty? || name.start_with?(':')

            headers[name] = value
          elsif line.start_with?(':')
            # h2c-style pseudo-header (":method: GET" etc.)
            # The format is: colon + name + colon + space + value
            second = line.index(':', 1)
            next if second.nil?

            name = line[1...second].strip
            value = line[(second + 1)..].to_s.strip
            next if name.empty? || value.empty?

            pseudo_name = case name
                          when 'method' then 'x-rq4-h2-method'
                          when 'scheme' then 'x-rq4-h2-scheme'
                          when 'authority' then 'host'
                          when 'path' then 'x-rq4-h2-path'
                          else "x-rq4-h2-#{name}"
                          end
            headers[pseudo_name] = value
          end
        end

        headers
      end
    end
  end
end
