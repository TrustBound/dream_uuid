//// Checks that each UUID comes back the same through youid.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, to_string}
import gleam/int
import gleam/list.{filter, length, map, take}
import gleam/option.{Some}
import gleam/result
import gleam/string.{join}
import snippets/youid_interop.{from_youid, to_youid}

/// Checks that each UUID comes back the same through youid.
///
/// ```gleam
/// uuids
/// |> should
/// |> survive_youid_round_trip()
/// |> or_fail_with("Expected each UUID back")
/// ```
pub fn survive_youid_round_trip(
  result: MatchResult(List(Uuid)),
) -> MatchResult(List(Uuid)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(values: List(Uuid)) -> MatchResult(List(Uuid)) {
  case filter(values, changes) {
    [] -> MatchOk(values)
    changed ->
      failure(
        int.to_string(length(changed))
          <> " UUIDs, for example "
          <> join(map(take(changed, 3), to_string), ", "),
        "Expected each UUID to come back through youid",
      )
  }
}

fn changes(uuid: Uuid) -> Bool {
  result.try(to_youid(uuid), from_youid_or_nil) != Ok(uuid)
}

fn from_youid_or_nil(other) {
  from_youid(other) |> result.replace_error(Nil)
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "survive_youid_round_trip",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
