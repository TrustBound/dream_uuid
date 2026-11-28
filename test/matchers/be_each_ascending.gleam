//// Checks that each list of UUIDs is in ascending order.

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import dream_uuid.{type Uuid, compare}
import gleam/int.{to_string}
import gleam/list.{any, drop, filter, index_map, map, zip}
import gleam/option.{Some}
import gleam/order.{Lt}
import gleam/string.{join}

/// Checks that each list of UUIDs is in ascending order.
///
/// ```gleam
/// lists
/// |> should
/// |> be_each_ascending()
/// |> or_fail_with("Expected each list to ascend")
/// ```
pub fn be_each_ascending(
  result: MatchResult(List(List(Uuid))),
) -> MatchResult(List(List(Uuid))) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(values) -> check(values)
  }
}

fn check(values: List(List(Uuid))) -> MatchResult(List(List(Uuid))) {
  case index_map(values, numbered) |> filter(is_out_of_order) {
    [] -> MatchOk(values)
    out_of_order ->
      failure(
        "lists " <> join(map(out_of_order, list_number), ", "),
        "Expected each list to ascend",
      )
  }
}

fn numbered(uuids: List(Uuid), index: Int) -> #(Int, List(Uuid)) {
  #(index, uuids)
}

fn is_out_of_order(numbered_list: #(Int, List(Uuid))) -> Bool {
  let uuids = numbered_list.1
  zip(uuids, drop(uuids, 1)) |> any(pair_out_of_order)
}

fn pair_out_of_order(pair: #(Uuid, Uuid)) -> Bool {
  compare(pair.0, pair.1) != Lt
}

fn list_number(numbered_list: #(Int, List(Uuid))) -> String {
  to_string(numbered_list.0)
}

fn failure(actual: String, description: String) -> MatchResult(a) {
  MatchFailed(AssertionFailure(
    operator: "be_each_ascending",
    message: "",
    payload: Some(CustomMatcherFailure(actual:, description:)),
  ))
}
