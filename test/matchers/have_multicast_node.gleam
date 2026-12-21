//// Checks that the node of a UUID has the multicast bit, the mark of a random node.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, node, to_string}
import gleam/int.{bitwise_and}
import gleam/option.{None, Some}

/// Checks that the node of a UUID has the multicast bit, the mark of a random node.
///
/// ```gleam
/// v1()
/// |> should
/// |> have_multicast_node()
/// |> or_fail_with("Expected the multicast bit")
/// ```
pub fn have_multicast_node(result: MatchResult(Uuid)) -> MatchResult(Uuid) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(value: Uuid) -> MatchResult(Uuid) {
  case node(value) {
    Some(found) -> validate_multicast_bit(value, found)
    None -> failure(to_string(value), "Expected a UUID with a node")
  }
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "have_multicast_node",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}

fn validate_multicast_bit(value: Uuid, found: Int) -> MatchResult(Uuid) {
  case bitwise_and(found, 0x010000000000) {
    0 -> failure(to_string(value), "Expected the multicast bit in the node")
    _ -> MatchOk(value)
  }
}
