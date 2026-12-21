//// Checks that the SHA-1 in pure Gleam gives the digest of Erlang for each input.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid/name/sha1.{sha1}
import gleam/bit_array.{byte_size}
import gleam/int.{to_string}
import gleam/list.{filter, length, map, take}
import gleam/option.{Some}
import gleam/string.{inspect}

/// Checks that the SHA-1 in pure Gleam gives the digest of Erlang for each input.
///
/// ```gleam
/// inputs
/// |> should
/// |> match_erlang_sha1()
/// |> or_fail_with("Expected the digest of Erlang")
/// ```
pub fn match_erlang_sha1(
  result: MatchResult(List(BitArray)),
) -> MatchResult(List(BitArray)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(values: List(BitArray)) -> MatchResult(List(BitArray)) {
  case filter(values, differs) {
    [] -> MatchOk(values)
    wrong ->
      failure(
        to_string(length(wrong))
          <> " inputs, of the lengths "
          <> inspect(map(take(wrong, 5), byte_size)),
        "Expected the SHA-1 digest of Erlang for each input",
      )
  }
}

fn differs(data: BitArray) -> Bool {
  let #(a, b, c, d, e) = sha1(data)
  <<a:32, b:32, c:32, d:32, e:32>> != erlang_sha1(data)
}

@external(erlang, "dream_uuid_test_ffi", "erlang_sha1")
fn erlang_sha1(data: BitArray) -> BitArray

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "match_erlang_sha1",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
