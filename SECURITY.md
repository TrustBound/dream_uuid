# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.x     | ✅ Active support  |

## What dream_uuid Is

dream_uuid is one Gleam type and its functions. It reads no files, opens no connections, and writes no logs. It reads the wall clock and the random source of the runtime.

## What dream_uuid Is Responsible For

- **Random bits**: v4, v6, v7 and the v1 node use the cryptographically strong source of the runtime: `crypto:strong_rand_bytes/1` on Erlang, `crypto.getRandomValues` on JavaScript.
- **No MAC address**: the node of v1 and v6 is random, with the multicast bit set. dream_uuid never reads a network interface.
- **Exact parsing**: `from_string` and `from_urn` accept one form each, and refuse each other text with an exact error.

## What You Are Responsible For

- **Secrets**: a UUID is an ID, not a secret. Do not use a UUID as a password, a session token or an access key.
- **Time in IDs**: v1, v6 and v7 hold the time when they were made. Use v4 when an ID must not show a time.
- **Name-based IDs**: v3 and v5 of the same name give the same UUID. Anyone who knows the namespace and the name can make it.

## Reporting a Vulnerability

**Do not report security vulnerabilities through public GitHub issues.**

Email: **engineering@trustbound.ai**

### What to Include

- **Type of vulnerability**
- **Location** in dream_uuid's code (file and function)
- **Steps to reproduce** with a minimal example
- **Impact**: what can an attacker do?
- **Proof of concept** if you have one

Report vulnerabilities in **dream_uuid's code**, not in your application code.

### What to Expect

1. **Acknowledgment** within 48 hours
2. **Assessment** within 7 days
3. **Fix** coordinated with you on timing
4. **Release** with a security advisory
5. **Credit** in the advisory, if you want it

## Known Non-Issues

These are not dream_uuid vulnerabilities:

- The time in a v1, v6 or v7 UUID. RFC 9562 defines it.
- A v3 or v5 UUID that someone else can make from the same namespace and name.
- A crash with `low_entropy` on Erlang when the operating system has no entropy. dream_uuid does not make a UUID from weak random bits.

## Dependencies

- **gleam_stdlib**

## Questions?

- **Security questions**: engineering@trustbound.ai
- **Other issues**: [GitHub Issues](https://github.com/TrustBound/dream_uuid/issues)
- **General discussion**: [GitHub Discussions](https://github.com/TrustBound/dream/discussions)
