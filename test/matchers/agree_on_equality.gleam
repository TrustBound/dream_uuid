//// Checks that `equal` agrees with `compare` for the UUIDs of each pair of 16-byte values.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, compare, equal, parse_bytes}
import fixtures/required_uuid.{require_uuid}
import gleam/int.{to_string}
import gleam/list.{filter, length, take}
import gleam/option.{Some}
import gleam/order.{Eq}
import gleam/string.{inspect}

/// Checks that `equal` agrees with `compare` for the UUIDs of each pair of 16-byte values.
///
/// ```gleam
/// pairs
/// |> should
/// |> agree_on_equality()
/// |> or_fail_with("Expected equal to agree with compare")
/// ```
pub fn agree_on_equality(
  result: MatchResult(List(#(BitArray, BitArray))),
) -> MatchResult(List(#(BitArray, BitArray))) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(
  values: List(#(BitArray, BitArray)),
) -> MatchResult(List(#(BitArray, BitArray))) {
  case filter(values, disagrees) {
    [] -> MatchOk(values)
    wrong ->
      failure(
        to_string(length(wrong))
          <> " pairs, for example "
          <> inspect(take(wrong, 3)),
        "Expected equal to agree with compare for each pair",
      )
  }
}

fn disagrees(pair: #(BitArray, BitArray)) -> Bool {
  equal(uuid(pair.0), uuid(pair.1))
  != { compare(uuid(pair.0), uuid(pair.1)) == Eq }
}

fn uuid(bytes: BitArray) -> Uuid {
  require_uuid(parse_bytes(bytes))
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "agree_on_equality",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
