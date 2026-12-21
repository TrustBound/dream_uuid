//// Checks that the UUIDs of each pair of 16-byte values sort as the bytes do.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, compare, parse_bytes}
import fixtures/required_uuid.{require_uuid}
import gleam/bit_array
import gleam/int.{to_string}
import gleam/list.{filter, length, take}
import gleam/option.{Some}
import gleam/string.{inspect}

/// Checks that the UUIDs of each pair of 16-byte values sort as the bytes do.
///
/// ```gleam
/// pairs
/// |> should
/// |> sort_as_bytes()
/// |> or_fail_with("Expected the order of the bytes")
/// ```
pub fn sort_as_bytes(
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
  case filter(values, sorts_otherwise) {
    [] -> MatchOk(values)
    wrong ->
      failure(
        to_string(length(wrong))
          <> " pairs, for example "
          <> inspect(take(wrong, 3)),
        "Expected each pair of UUIDs to sort as its bytes do",
      )
  }
}

fn sorts_otherwise(pair: #(BitArray, BitArray)) -> Bool {
  compare(uuid(pair.0), uuid(pair.1)) != bit_array.compare(pair.0, pair.1)
}

fn uuid(bytes: BitArray) -> Uuid {
  require_uuid(parse_bytes(bytes))
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "sort_as_bytes",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
