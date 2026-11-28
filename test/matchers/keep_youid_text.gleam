//// Checks that each youid UUID keeps its text in dream_uuid.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid
import gleam/int
import gleam/list.{filter, length, map, take}
import gleam/option.{Some}
import gleam/result
import gleam/string.{join, lowercase}
import snippets/youid_interop.{from_youid}
import youid/uuid.{type Uuid} as youid

/// Checks that each youid UUID keeps its text in dream_uuid.
///
/// ```gleam
/// [youid.v1(), youid.v4(), youid.v7()]
/// |> should
/// |> keep_youid_text()
/// |> or_fail_with("Expected the same text")
/// ```
pub fn keep_youid_text(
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
          <> join(map(take(changed, 3), youid.to_string), ", "),
        "Expected each youid UUID to keep its text",
      )
  }
}

fn changes(uuid: Uuid) -> Bool {
  result.map(from_youid(uuid), dream_uuid.to_string)
  != Ok(lowercase(youid.to_string(uuid)))
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "keep_youid_text",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
