//// Checks that each UUID of a list has the version `expected`.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, type Version, to_string, version}
import gleam/int
import gleam/list.{filter, length, map, take}
import gleam/option.{Some}
import gleam/string.{inspect, join}

/// Checks that each UUID of a list has the version `expected`.
///
/// ```gleam
/// uuids
/// |> should
/// |> all_have_version(V4)
/// |> or_fail_with("Expected the same version for each UUID")
/// ```
pub fn all_have_version(
  result: MatchResult(List(Uuid)),
  expected: Version,
) -> MatchResult(List(Uuid)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values, expected)
  }
}

fn check(values: List(Uuid), expected: Version) -> MatchResult(List(Uuid)) {
  case filter(values, has_other_version(_, expected)) {
    [] -> MatchOk(values)
    others ->
      failure(
        int.to_string(length(others))
          <> " UUIDs, for example "
          <> join(map(take(others, 3), to_string), ", "),
        "Expected the version " <> inspect(expected) <> " for each UUID",
      )
  }
}

fn has_other_version(uuid: Uuid, expected: Version) -> Bool {
  version(uuid) != expected
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "all_have_version",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
