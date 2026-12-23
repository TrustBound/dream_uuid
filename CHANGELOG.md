# Changelog

All notable changes to Dream UUID will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - Unreleased

### Changed

- Run the release checks on main in a separate verification job. The publishing job checks the tag and commit again and records the checksum returned by Hex.

### Breaking

- Rename 14 parsers, builders and field readers. Follow the [migration table](releases/release-2.0.0.md#migration-guide). Stored UUIDs and argument labels are unchanged.

### Added

- Align development requirements with the [Rangefinder results](COMPATIBILITY.md). Runtime dependencies are unchanged.
- Convert parsing, size and field failures to Dream Errors 2 with their original causes.
- Use an application clock for time-based UUIDs and inspect the portable name digests when checking legacy IDs.
- Run the full Dream Standards checks and execute all reference examples with the existing UUID test suite.

### Fixed

- Show runtime and development dependencies in separate sections in the [Rangefinder example](COMPATIBILITY_REPORT.md#recommended-gleamtoml).

## [1.0.0] - 2026-11-28

### Added
- `dream_uuid.Uuid`, a UUID of 128 bits. Each 128-bit value is a valid
  `Uuid`, also the nil UUID, the max UUID, v6, v8 and the versions that
  RFC 9562 does not define.
- `from_bit_array` and `to_bit_array`. `from_bit_array` examines only the
  size, and gives `SizeError(expected_bits, bits)` for each other size.
- `from_string` and `to_string` for the canonical form, in any case, and
  `from_urn` and `to_urn` for the URN form. Braces and the 32-digit form
  are refused. `ParseError` has the cases `WrongLength(length)`,
  `InvalidCharacter(position, character)` and `MissingUrnPrefix`.
- `nil`, `max`, `is_nil`, `is_max`, `version`, `variant`, `compare` and
  `equal`.
- The generators `v1`, `v3`, `v4`, `v5`, `v6` and `v7`, and the builders
  `v1_from`, `v3_bytes`, `v4_from`, `v5_bytes`, `v6_from`, `v7_at`,
  `v7_from` and `v8`, with `FieldError` for a field out of its range.
- The namespaces `namespace_dns`, `namespace_url`, `namespace_oid` and
  `namespace_x500`.
- `unix_milliseconds`, `unix_seconds_and_nanoseconds`, `clock_sequence`
  and `node`.
- v7 in strict order for all callers on one BEAM node (an atomic counter)
  or in one JavaScript realm (a `BigInt` counter), with method 3 of
  RFC 9562 section 6.2. v1 and v6 use a second counter. No process.
- Each v6 gets a new random clock sequence and node. The v1 node and
  clock sequence are random and made one time when the module loads.
- Erlang and JavaScript. On JavaScript, v3 and v5 use MD5 and SHA-1 in
  pure Gleam, and no value above 2^53 is ever a JavaScript number.
- The guide "Using Dream UUID", with the youid conversion as a tested
  snippet.

### Testing
- 283 tests, 0 failed, 100.0% line coverage on the BEAM (315 of 315 lines). The run took 2.95 seconds of wall time, and the runner reports 5.4 seconds of test time. Mode: one `gleam test` with line coverage on. Machine: Apple M1 Max, 10 cores, 64 GB, macOS 26.5.1, OTP 29, Gleam 1.19.2.
- The tests run on the BEAM only, and line coverage is measured on the BEAM only. CI compiles the package for JavaScript.
- The proof: every test vector of RFC 9562 Appendix A and B, 10,000 random round trips through the bytes, the text and the URN form, v7 and v6 in strict order for bursts of 100,000 and for 16 processes of 20,000 at the same time, a clock that goes back one hour, the four namespaces, and each parse error with its exact value.
