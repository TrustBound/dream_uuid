//// Checks that each UUID of a list has the variant `expected`.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, type Variant, to_string, variant}
import gleam/int
import gleam/list.{filter, length, map, take}
import gleam/option.{Some}
import gleam/string.{inspect, join}

/// Checks that each UUID of a list has the variant `expected`.
///
/// ```gleam
/// uuids
/// |> should
/// |> all_have_variant(Rfc)
/// |> or_fail_with("Expected the same variant for each UUID")
/// ```
pub fn all_have_variant(
  result: MatchResult(List(Uuid)),
  expected: Variant,
) -> MatchResult(List(Uuid)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values, expected)
  }
}

fn check(values: List(Uuid), expected: Variant) -> MatchResult(List(Uuid)) {
  case filter(values, has_other_variant(_, expected)) {
    [] -> MatchOk(values)
    others ->
      failure(
        int.to_string(length(others))
          <> " UUIDs, for example "
          <> join(map(take(others, 3), to_string), ", "),
        "Expected the variant " <> inspect(expected) <> " for each UUID",
      )
  }
}

fn has_other_variant(uuid: Uuid, expected: Variant) -> Bool {
  variant(uuid) != expected
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "all_have_variant",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
