# frozen_string_literal: true

require 'optparse'
require 'rq4'
require_relative 'curl_verbose_parser'

module Rq4
  module Cli
    module CliRunner
      module_function

      def run(argv)
        command = argv.shift

        case command
        when 'test'
          dispatch_test
        when 'version'
          dispatch_version
        when 'fingerprint'
          dispatch_fingerprint(argv)
        when nil, '-h', '--help'
          print_usage($stdout)
          0
        else
          warn "Unknown command: #{command}"
          print_usage($stderr)
          1
        end
      end

      def dispatch_test
        report = Rq4.run_test_vectors
        report[:results].each do |r|
          marker = r[:ok] ? '✓' : '✗'
          line = "#{marker} #{r[:name]}: #{r[:actual]}"
          line += " (expected #{r[:expected]})" unless r[:ok]
          puts line
        end
        puts "\n#{report[:passed]} passed, #{report[:failed]} failed"
        report[:failed].zero? ? 0 : 1
      end

      def dispatch_version
        puts Rq4::VERSION
        0
      end

      def dispatch_fingerprint(argv)
        method = 'GET'
        has_body = false
        from_curl = false
        file = nil

        parser = OptionParser.new do |opts|
          opts.on('--method METHOD', 'HTTP method (default: GET)') { |m| method = m }
          opts.on('--has-body', 'Mark the request as having a body') { has_body = true }
          opts.on('--from-curl-verbose', 'Parse curl -v output (skip * and < lines, parse > Header: value)') { from_curl = true }
          opts.on('--from-file FILE', 'Read headers from a file (one per line, "Header: value")') { |f| file = f }
        end

        parser.parse!(argv)

        text =
          if file
            File.read(file)
          elsif !$stdin.tty?
            $stdin.read
          else
            print_usage($stderr)
            warn 'No input: pipe headers to stdin or use --from-file'
            return 1
          end

        headers =
          if from_curl
            Rq4::Cli::CurlVerboseParser.parse(text)
          else
            parse_flat_headers(text)
          end

        result = Rq4.compute(Rq4::RequestAdapter.from_headers(headers, method: method, has_body: has_body))
        puts result.fingerprint
        0
      end

      def parse_flat_headers(text)
        headers = {}
        text.each_line do |raw|
          line = raw.chomp
          next if line.empty? || line.start_with?('#')

          eq = line.index(':')
          next if eq.nil?

          name = line[0...eq].strip
          value = line[(eq + 1)..].strip
          headers[name] = value unless name.empty?
        end
        headers
      end

      def print_usage(io)
        io.puts 'Usage: rq4 <command> [options]'
        io.puts ''
        io.puts 'Commands:'
        io.puts '  test                  Run the embedded test vectors'
        io.puts '  version               Print the gem version'
        io.puts '  fingerprint           Compute RQ4 from stdin/file headers'
        io.puts ''
        io.puts 'Fingerprint options:'
        io.puts '  --method METHOD       HTTP method (default: GET)'
        io.puts '  --has-body            Mark the request as having a body'
        io.puts '  --from-curl-verbose   Parse curl -v output'
        io.puts '  --from-file FILE      Read headers from FILE'
      end
    end
  end
end
