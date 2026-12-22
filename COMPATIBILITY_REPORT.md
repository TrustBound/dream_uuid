# Dependency Compatibility Analysis Report

**Project**: `.`
**Generated**: 2026-12-22
**Duration**: 5m 59s

## Summary

| Metric              | Value                         |
|---------------------|-------------------------------|
| Packages analyzed   | 9                             |
| Full range found    | 9                             |
| Partial range found | 0                             |
| No range found      | 0                             |
| Skipped             | 0                             |
| Versions tested     | 194                           |
| Versions skipped    | 0 (below theoretical minimum) |

## Test Configuration

**Test commands**:
  - `gleam test`

**Include dev dependencies**: Yes
**Excluded packages**: None
**Resolve only**: No

## Combination Test Result: PASSED

All discovered minimum versions work together!

**Resolved versions at minimums**:

| Package         | Version |
|-----------------|---------|
| dream_errors    | 2.0.0   |
| dream_quality   | 1.0.0   |
| dream_snippets  | 1.0.0   |
| dream_standards | 1.0.0   |
| dream_test      | 3.0.0   |
| gleam_erlang    | 1.1.0   |
| gleam_stdlib    | 1.0.0   |
| gleam_time      | 1.6.0   |
| youid           | 1.5.0   |

## Quick Wins

These packages can have their minimum version lowered based on testing:

| Package | Current Min | Discovered Min | Versions Gained |
|---------|-------------|----------------|-----------------|
| youid   | 1.6.0       | **1.5.0**      | +1              |

## Recommended gleam.toml

Keep the runtime and development requirements in their respective sections of `gleam.toml`.

### Runtime dependencies <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/gleam.toml#L17-L19"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
[dependencies]
dream_errors = ">= 2.0.0 and < 3.0.0"
gleam_stdlib = ">= 1.0.0 and < 2.0.0"
```

### Development dependencies <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/gleam.toml#L21-L28"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
[dev-dependencies]
dream_test = ">= 3.0.0 and < 4.0.0"
dream_snippets = ">= 1.0.0 and < 2.0.0"
gleam_erlang = ">= 1.1.0 and < 2.0.0"
gleam_time = ">= 1.6.0 and < 2.0.0"
youid = ">= 1.5.0 and < 2.0.0"
dream_quality = ">= 1.0.0 and < 2.0.0"
dream_standards = ">= 1.0.0 and < 2.0.0"
```

## Bottleneck Analysis

These dependencies have version constraints forced by other packages:

- **dream_errors**: Minimum >= 2.0.0 (forced by: dream_quality)
- **gleam_stdlib**: Minimum >= 1.0.0 (forced by: dream_errors, dream_quality, dream_snippets, dream_standards)
- **dream_quality**: Minimum >= 1.0.0 (forced by: dream_standards)
- **gleam_erlang**: Minimum >= 1.0.0 (forced by: dream_test)
- **gleam_time**: Minimum >= 1.0.0 (forced by: youid)

## Full Compatibility Table

| Package         | Current Constraint   | Lowest | Highest | Available | Tested | Status |
|-----------------|----------------------|--------|---------|-----------|--------|--------|
| dream_errors    | >= 2.0.0 and < 3.0.0 | 2.0.0  | 2.0.0   | 2         | 2      | ✅      |
| gleam_stdlib    | >= 1.0.0 and < 2.0.0 | 1.0.0  | 1.3.2   | 106       | 106    | ✅      |
| dream_quality   | 1.0.0                | 1.0.0  | 1.0.0   | 1         | 1      | ✅      |
| dream_snippets  | >= 1.0.0 and < 2.0.0 | 1.0.0  | 1.0.0   | 1         | 1      | ✅      |
| dream_standards | 1.0.0                | 1.0.0  | 1.0.0   | 1         | 1      | ✅      |
| dream_test      | >= 3.0.0 and < 4.0.0 | 3.0.0  | 3.1.0   | 12        | 12     | ✅      |
| gleam_erlang    | >= 1.0.0 and < 2.0.0 | 1.1.0  | 1.3.0   | 46        | 46     | ✅      |
| gleam_time      | >= 1.0.0 and < 2.0.0 | 1.6.0  | 1.12.0  | 15        | 15     | ✅      |
| youid           | >= 1.6.0 and < 2.0.0 | 1.5.0  | 1.6.2   | 10        | 10     | ✅      |

## Resolved Dependencies at Boundaries



What other dependencies resolved to when each package was pinned at its boundaries:



### dream_errors

**At lowest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

**At highest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

### gleam_stdlib

**At lowest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.0.0
  - gleam_time: 1.11.0
  - youid: 1.6.1

**At highest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

### dream_quality

**At lowest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

**At highest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

### dream_snippets

**At lowest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

**At highest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

### dream_standards

**At lowest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

**At highest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

### dream_test

**At lowest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.0.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

**At highest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

### gleam_erlang

**At lowest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.1.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

**At highest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

### gleam_time

**At lowest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.6.0
  - youid: 1.6.2

**At highest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2

### youid

**At lowest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.5.0

**At highest**:
  - dream_errors: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - youid: 1.6.2



## Methodology

1. Parse `gleam.toml` to extract dependencies
2. Fetch available versions for each package from Hex.pm
3. Build constraint matrix to identify theoretical minimum versions
4. For each package, use binary search to find:
   - **Lowest compatible**: Start from theoretical minimum, search upward
   - **Highest compatible**: Start from newest version, search downward
5. For each version tested:
   - Pin the package to that exact version (`== X.Y.Z`)
   - Open all other packages to `>= 0.0.0`
   - Run `gleam deps download` to verify resolution
   - Run configured test commands
6. Test all discovered minimums together (combination test)
7. Generate reports