//// Helpers for the tests: a seeded random source, an order count, and the
//// processes of the concurrency tests.

import dream_uuid.{type Uuid, compare}
import gleam/erlang/process.{new_subject, receive, send, spawn}
import gleam/int.{
  bitwise_and, bitwise_exclusive_or, bitwise_shift_left, bitwise_shift_right,
}
import gleam/list.{filter_map, flat_map, map, repeat, reverse}
import gleam/order.{Eq, Gt, Lt}
import gleam/set.{from_list, size}

/// The next state of a xorshift32 source. Each value stays below 2^32.
pub fn next_word(state: Int) -> Int {
  let x =
    bitwise_exclusive_or(
      state,
      bitwise_and(bitwise_shift_left(state, 13), 0xffffffff),
    )
  let x = bitwise_exclusive_or(x, bitwise_shift_right(x, 17))
  bitwise_exclusive_or(x, bitwise_and(bitwise_shift_left(x, 5), 0xffffffff))
}

/// `count` values of 16 bytes from a seed. The same seed gives the same
/// values.
pub fn random_blocks(seed: Int, count: Int) -> List(BitArray) {
  blocks(seed, count, [])
}

fn blocks(state: Int, count: Int, found: List(BitArray)) -> List(BitArray) {
  case count {
    0 -> reverse(found)
    _ -> {
      let a = next_word(state)
      let b = next_word(a)
      let c = next_word(b)
      let d = next_word(c)
      blocks(d, count - 1, [<<a:32, b:32, c:32, d:32>>, ..found])
    }
  }
}

/// A seed from 1 to 2^32 - 1, from the clock.
pub fn new_seed() -> Int {
  system_time_microseconds() % 0xfffffffe + 1
}

/// The count of neighbours that are not in strictly ascending order.
pub fn out_of_order(uuids: List(Uuid)) -> Int {
  case uuids {
    [first, second, ..rest] ->
      case compare(first, second) {
        Lt -> out_of_order([second, ..rest])
        Eq | Gt -> 1 + out_of_order([second, ..rest])
      }
    _ -> 0
  }
}

/// The count of different values.
pub fn unique_count(values: List(a)) -> Int {
  values |> from_list |> size
}

/// `count` values from `make`, in the order of the calls.
pub fn make_many(make: fn() -> a, count: Int) -> List(a) {
  repeat(Nil, count) |> map(fn(_) { make() })
}

/// The lists of `processes` processes that each make `count` values at the
/// same time. Each process ends when its list is done.
pub fn make_in_processes(
  make: fn() -> a,
  processes: Int,
  count: Int,
) -> List(List(a)) {
  let subject = new_subject()
  repeat(Nil, processes)
  |> map(fn(_) { spawn(fn() { send(subject, make_many(make, count)) }) })
  |> filter_map(fn(_) { receive(subject, 60_000) })
}

/// All values of the lists, in one list.
pub fn all(lists: List(List(a))) -> List(a) {
  flat_map(lists, fn(values) { values })
}

/// The Unix time in milliseconds, from the Erlang clock.
pub fn system_time_milliseconds() -> Int {
  system_time_microseconds() / 1000
}

@external(erlang, "dream_uuid_test_ffi", "system_time_microseconds")
fn system_time_microseconds() -> Int
