//// Checks that each value of a list is the same value.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import gleam/int.{to_string}
import gleam/option.{Some}
import gleam/set.{from_list, size}

/// Checks that each value of a list is the same value.
///
/// ```gleam
/// nodes
/// |> should
/// |> be_all_the_same()
/// |> or_fail_with("Expected one node")
/// ```
pub fn be_all_the_same(result: MatchResult(List(a))) -> MatchResult(List(a)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(values: List(a)) -> MatchResult(List(a)) {
  let different = size(from_list(values))
  case different {
    0 | 1 -> MatchOk(values)
    _ ->
      failure(
        to_string(different) <> " different values",
        "Expected each value to be the same",
      )
  }
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "be_all_the_same",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
