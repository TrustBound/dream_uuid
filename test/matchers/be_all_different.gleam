//// Checks that no two values of a list are the same.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import gleam/int.{to_string}
import gleam/list.{length}
import gleam/option.{Some}
import gleam/set.{from_list, size}

/// Checks that no two values of a list are the same.
///
/// ```gleam
/// uuids
/// |> should
/// |> have_length(10_000)
/// |> be_all_different()
/// |> or_fail_with("Expected 10,000 different UUIDs")
/// ```
pub fn be_all_different(result: MatchResult(List(a))) -> MatchResult(List(a)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(values: List(a)) -> MatchResult(List(a)) {
  let repeated = length(values) - size(from_list(values))
  case repeated {
    0 -> MatchOk(values)
    _ ->
      failure(
        to_string(repeated) <> " repeated values",
        "Expected each value to be different",
      )
  }
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "be_all_different",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
