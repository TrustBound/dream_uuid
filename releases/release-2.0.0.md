# Dream UUID 2.0.0 Release Notes

**Release Date:** Unreleased

## Key Highlights

Existing UUIDs keep the same text, bits and ordering. The changes affect how applications call the library. Code that shares an error handler across packages can now keep the exact UUID failure.

## What's New

Use `parse_error_to_error`, `field_error_to_error` and `size_error_to_error` at the point where your application handles Dream Errors 2. Each returns `Invalid` with the original typed cause. Keep the original result when you want to handle a specific parse or field failure directly.

Applications with an external clock can supply its readings to `create_v1_at_clock`, `create_v6_at_clock` and `create_v7_at_clock`. They advance the same monotonic counters as the standard generators. Use the field builders when you need to reproduce a specific ID. The portable `dream_uuid/name/md5` and `dream_uuid/name/sha1` modules allow importers to verify the legacy name bytes before the UUID version and variant bits are set.

## Removed

The old names in the migration table have been removed.

## Testing

On a Mac13,1, the BEAM suite passed 321 tests and covered all 326 executable source lines, including the Erlang bindings. It checks the RFC vectors, clock rollback, malformed fields, each typed cause and each reference example. The JavaScript documentation build checks the second compilation target.

## Upgrading

Set `dream_uuid` to `>= 2.0.0 and < 3.0.0` and resolve dependencies. If you use Dream Errors directly, select version 2. Update imports, function references and calls. Leave argument labels such as `clock_sequence:` and `unix_milliseconds:` in place. Code using youid keeps its own names.

### Migration Guide

| 1.0.0 | 2.0.0 |
|---|---|
| `from_bit_array` | `parse_bytes` |
| `from_string` | `parse_string` |
| `from_urn` | `parse_urn` |
| `to_urn` | `to_urn_string` |
| `unix_milliseconds` | `get_unix_milliseconds` |
| `unix_seconds_and_nanoseconds` | `get_unix_seconds_and_nanoseconds` |
| `clock_sequence` | `get_clock_sequence` |
| `v1_from` | `build_v1` |
| `v3_bytes` | `create_v3_from_bytes` |
| `v4_from` | `build_v4` |
| `v5_bytes` | `create_v5_from_bytes` |
| `v6_from` | `build_v6` |
| `v7_at` | `create_v7_at` |
| `v7_from` | `build_v7` |

## Documentation

See the [guide](https://github.com/TrustBound/dream_uuid/blob/2.0.0/docs/guides/using-dream-uuid.md) and [API reference](https://hexdocs.pm/dream_uuid/2.0.0/).

## Community

[Report an issue](https://github.com/TrustBound/dream_uuid/issues) or [ask a question](https://github.com/TrustBound/dream/discussions).
