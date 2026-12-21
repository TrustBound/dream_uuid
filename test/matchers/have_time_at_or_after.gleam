//// Checks that the time of a UUID is the time of `earlier` or later.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, get_unix_milliseconds, to_string}
import gleam/option.{Some}

/// Checks that the time of a UUID is the time of `earlier` or later.
///
/// ```gleam
/// second
/// |> should
/// |> have_time_at_or_after(first)
/// |> or_fail_with("Expected the second time at or after the first")
/// ```
pub fn have_time_at_or_after(
  result: MatchResult(Uuid),
  earlier earlier: Uuid,
) -> MatchResult(Uuid) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values, earlier)
  }
}

fn check(value: Uuid, earlier: Uuid) -> MatchResult(Uuid) {
  case get_unix_milliseconds(earlier), get_unix_milliseconds(value) {
    Some(earlier_time), Some(time) if time >= earlier_time -> MatchOk(value)
    _, _ ->
      failure(
        to_string(value) <> " after " <> to_string(earlier),
        "Expected a time at or after the time of the earlier UUID",
      )
  }
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "have_time_at_or_after",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
