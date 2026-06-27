# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-06-16

### Added

- Initial Ruby port of rq4 v2.0.1
- `Rq4.compute(input)` — per-request 4-dimension RQ4 fingerprint computation
- `Rq4.from_rack_env(env)` and `Rq4.from_headers(...)` — Rack/header adapters
- `Rq4.run_test_vectors` — single canonical test-vector runner
- The 9 reference test vectors from rq4 v2.0.1, asserted as the parity gate
- `Rq4::S.track_session(store, session_id, result, ttl_seconds = 1200)` — RQ4-S session state machine
- `Rq4::S.get_session_id(cookie_header)` — session-id extraction from request cookies
- `Rq4::S::SessionState`, `Rq4::S::Verdict` — value objects
- `Rq4::S::MemoryStore` — in-process `SessionStore` (Mutex-protected, TTL via wall clock)
- `Rq4::S::RedisStore` — Redis-backed `SessionStore` (djb2 key hash, JSON serialization, `EX` TTL)
- `Rq4::S::SessionStore` — async-capable interface contract
- `Rq4::Rack::Middleware` — Rack middleware (computes fingerprint, tracks session, short-circuits on `:transition` / `:compromised`)
- `Rq4::Rack::Helper` — Sinatra/Roda mixin
- `bin/rq4` CLI with `test`, `version`, and `fingerprint` subcommands
- `rq4 fingerprint --from-curl-verbose` — parse `curl -v` output
- RSpec coverage of all evaluators, the request adapter, both stores, the middleware, the CLI, and the parity suite
