//// Checks that each value of 16 bytes comes back the same through a UUID.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{parse_bytes, to_bit_array}
import gleam/int.{to_string}
import gleam/list.{filter, length, take}
import gleam/option.{Some}
import gleam/result
import gleam/string.{inspect}

/// Checks that each value of 16 bytes comes back the same through a UUID.
///
/// ```gleam
/// blocks
/// |> should
/// |> survive_byte_round_trip()
/// |> or_fail_with("Expected each value back")
/// ```
pub fn survive_byte_round_trip(
  result: MatchResult(List(BitArray)),
) -> MatchResult(List(BitArray)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(values: List(BitArray)) -> MatchResult(List(BitArray)) {
  case filter(values, changes) {
    [] -> MatchOk(values)
    changed ->
      failure(
        to_string(length(changed))
          <> " values, for example "
          <> inspect(take(changed, 3)),
        "Expected each value to come back from its UUID",
      )
  }
}

fn changes(bytes: BitArray) -> Bool {
  result.map(parse_bytes(bytes), to_bit_array) != Ok(bytes)
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "survive_byte_round_trip",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
