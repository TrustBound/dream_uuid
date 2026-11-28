//// Checks that the node of each UUID of a list has the multicast bit.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, node, to_string}
import gleam/int.{bitwise_and}
import gleam/list.{filter, length, map, take}
import gleam/option.{None, Some}
import gleam/string.{join}

/// Checks that the node of each UUID of a list has the multicast bit.
///
/// ```gleam
/// uuids
/// |> should
/// |> all_have_multicast_node()
/// |> or_fail_with("Expected the multicast bit in each node")
/// ```
pub fn all_have_multicast_node(
  result: MatchResult(List(Uuid)),
) -> MatchResult(List(Uuid)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(values: List(Uuid)) -> MatchResult(List(Uuid)) {
  case filter(values, lacks_multicast_bit) {
    [] -> MatchOk(values)
    others ->
      failure(
        int.to_string(length(others))
          <> " UUIDs, for example "
          <> join(map(take(others, 3), to_string), ", "),
        "Expected the multicast bit in each node",
      )
  }
}

fn lacks_multicast_bit(uuid: Uuid) -> Bool {
  case node(uuid) {
    Some(found) -> bitwise_and(found, 0x010000000000) == 0
    None -> True
  }
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "all_have_multicast_node",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
