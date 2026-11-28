//// Checks that each UUID of a list sorts after the one before it.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, compare, to_string}
import gleam/list.{drop, filter, map, take, zip}
import gleam/option.{Some}
import gleam/order.{Lt}
import gleam/string.{inspect}

/// Checks that each UUID of a list sorts after the one before it.
///
/// ```gleam
/// uuids
/// |> should
/// |> be_ascending()
/// |> or_fail_with("Expected each UUID after the one before it")
/// ```
pub fn be_ascending(
  result: MatchResult(List(Uuid)),
) -> MatchResult(List(Uuid)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(values: List(Uuid)) -> MatchResult(List(Uuid)) {
  case zip(values, drop(values, 1)) |> filter(is_out_of_order) {
    [] -> MatchOk(values)
    out_of_order ->
      failure(
        inspect(map(take(out_of_order, 3), pair_text)),
        "Expected each UUID to sort after the one before it",
      )
  }
}

fn is_out_of_order(pair: #(Uuid, Uuid)) -> Bool {
  compare(pair.0, pair.1) != Lt
}

fn pair_text(pair: #(Uuid, Uuid)) -> String {
  to_string(pair.0) <> " then " <> to_string(pair.1)
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "be_ascending",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
