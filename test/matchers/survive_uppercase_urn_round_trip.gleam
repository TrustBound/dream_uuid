//// Checks that each UUID comes back the same from its URN in uppercase.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, parse_urn, to_string, to_urn_string}
import gleam/int
import gleam/list.{filter, length, map, take}
import gleam/option.{Some}
import gleam/string.{join, uppercase}

/// Checks that each UUID comes back the same from its URN in uppercase.
///
/// ```gleam
/// uuids
/// |> should
/// |> survive_uppercase_urn_round_trip()
/// |> or_fail_with("Expected each UUID back")
/// ```
pub fn survive_uppercase_urn_round_trip(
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
        "Expected each UUID to come back the same from its URN in uppercase",
      )
  }
}

fn changes(uuid: Uuid) -> Bool {
  parse_urn(uppercase(to_urn_string(uuid))) != Ok(uuid)
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "survive_uppercase_urn_round_trip",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
