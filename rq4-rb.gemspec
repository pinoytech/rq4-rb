# frozen_string_literal: true

require_relative 'lib/rq4/version'

Gem::Specification.new do |spec|
  spec.name        = 'rq4-rb'
  spec.version     = Rq4::VERSION
  spec.authors     = ['pinoytech']
  spec.email       = ['pinoytech@users.noreply.github.com']
  spec.homepage    = 'https://github.com/pinoytech/rq4-rb'
  spec.summary     = 'Ruby port of rq4: Request Context Fingerprinting for HTTP bot detection.'
  spec.description = 'rq4-rb analyzes HTTP request headers for logically impossible browser states ' \
                     'and produces a 4-character fingerprint. Port of the rq4 v2.0.1 TypeScript ' \
                     'reference implementation. See https://github.com/rozetyp/rq4 for the upstream spec.'
  spec.license     = 'MIT'
  spec.required_ruby_version = '>= 3.3'

  spec.files = Dir[
    'lib/**/*.rb',
    'README.md',
    'LICENSE',
    'NOTICE',
    'UPSTREAM.md',
    'CHANGELOG.md',
    'rq4-rb.gemspec'
  ]
  spec.require_paths = ['lib']
  spec.bindir = 'bin'
  spec.executables = ['rq4']
  spec.metadata = {
    'homepage_uri' => spec.homepage,
    'source_code_uri' => spec.homepage,
    'bug_tracker_uri' => "#{spec.homepage}/issues",
    'changelog_uri' => "#{spec.homepage}/blob/main/CHANGELOG.md",
    'rubygems_mfa_required' => 'true'
  }

  # Runtime dependencies

  # rack is a hard runtime dep: the middleware is the primary integration point
  # and rack is universal in Ruby web stacks.
  spec.add_dependency 'rack', '>= 2.0', '< 4'

  # NOTE: redis is intentionally NOT declared in this gemspec. Consumers of
  # Rq4::S::RedisStore should add `gem "redis", "~> 5.0"` to their own Gemfile.
  # RedisStore self-loads `redis` at runtime and surfaces a clear LoadError if
  # the gem is absent. Keeping redis undeclared keeps the core gem lean for
  # users who only need MemoryStore or a custom SessionStore implementation.

  spec.post_install_message = <<~MSG
    rq4-rb #{Rq4::VERSION} installed.

    To use Rq4::S::RedisStore, also add `gem "redis", "~> 5.0"` to your Gemfile.
  MSG
end
