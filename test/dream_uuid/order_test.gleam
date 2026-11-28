//// The order of v7, v1 and v6: bursts, 16 processes at the same time, a
//// clock that goes back, and the shared state of the Erlang side.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  Rfc, V1, V6, V7, node, unix_milliseconds, v1, v1_at_clock, v6, v6_at_clock, v7,
  v7_at_clock, variant, version,
}
import dream_uuid/support.{
  all, make_in_processes, make_many, out_of_order, system_time_milliseconds,
  unique_count,
}
import gleam/int.{absolute_value, bitwise_and}
import gleam/list.{count, flatten}
import gleam/option.{None, Some}

pub fn tests() -> TestSuite {
  describe("the order of v7, v1 and v6", [
    group("v7", [
      it("100,000 v7 UUIDs from one process ascend", fn() {
        // Arrange
        let uuids = make_many(v7, 100_000)

        // Act
        let wrong = out_of_order(uuids)

        // Assert
        wrong
        |> should
        |> be_equal(0)
        |> or_fail_with("Expected 0 neighbours out of order")
      }),
      it("16 processes of 20,000 v7 give 320,000 different UUIDs", fn() {
        // Arrange
        let lists = make_in_processes(v7, 16, 20_000)

        // Act
        let different = unique_count(all(lists))

        // Assert
        different
        |> should
        |> be_equal(320_000)
        |> or_fail_with("Expected 320,000 different UUIDs")
      }),
      it("the list of each of 16 processes ascends", fn() {
        // Arrange
        let lists = make_in_processes(v7, 16, 20_000)

        // Act
        let ascending = count(lists, fn(uuids) { out_of_order(uuids) == 0 })

        // Assert
        ascending
        |> should
        |> be_equal(16)
        |> or_fail_with("Expected 16 ascending lists")
      }),
    ]),
    group("v6", [
      it("100,000 v6 UUIDs from one process ascend", fn() {
        // Arrange
        let uuids = make_many(v6, 100_000)

        // Act
        let wrong = out_of_order(uuids)

        // Assert
        wrong
        |> should
        |> be_equal(0)
        |> or_fail_with("Expected 0 neighbours out of order")
      }),
      it("16 processes of 20,000 v6 give 320,000 different UUIDs", fn() {
        // Arrange
        let lists = make_in_processes(v6, 16, 20_000)

        // Act
        let different = unique_count(all(lists))

        // Assert
        different
        |> should
        |> be_equal(320_000)
        |> or_fail_with("Expected 320,000 different UUIDs")
      }),
      it("the list of each of 16 processes ascends", fn() {
        // Arrange
        let lists = make_in_processes(v6, 16, 20_000)

        // Act
        let ascending = count(lists, fn(uuids) { out_of_order(uuids) == 0 })

        // Assert
        ascending
        |> should
        |> be_equal(16)
        |> or_fail_with("Expected 16 ascending lists")
      }),
    ]),
    group("v1 and v6 together", [
      it("100,000 v1 and v6 UUIDs from one process are all different", fn() {
        // Arrange
        let uuids = flatten(make_many(fn() { [v1(), v6()] }, 50_000))

        // Act
        let different = unique_count(uuids)

        // Assert
        different
        |> should
        |> be_equal(100_000)
        |> or_fail_with("Expected 100,000 different UUIDs")
      }),
      it("16 processes of 20,000 v1 UUIDs give 320,000 different UUIDs", fn() {
        // Arrange
        let lists = make_in_processes(v1, 16, 20_000)

        // Act
        let different = unique_count(all(lists))

        // Assert
        different
        |> should
        |> be_equal(320_000)
        |> or_fail_with("Expected 320,000 different UUIDs")
      }),
    ]),
    group("a clock that goes back", rollback_tests()),
    group("fields", field_tests()),
    group("the shared state", state_tests()),
  ])
}

fn rollback_tests() -> List(UnitNode) {
  [
    it("v7 ascends when the clock goes back one hour and comes again", fn() {
      // Arrange
      let now = system_time_milliseconds()

      // Act
      let uuids = [
        v7_at_clock(now, 0),
        v7_at_clock(now - 3_600_000, 0),
        v7_at_clock(now, 0),
      ]

      // Assert
      out_of_order(uuids)
      |> should
      |> be_equal(0)
      |> or_fail_with("Expected 0 neighbours out of order")
    }),
    it("v1 and v6 ascend when the clock goes back about one hour", fn() {
      // Arrange
      let #(high, low) = gregorian_now()

      // Act
      // 9 times 2^32 steps of 100 ns is about 64 minutes.
      let uuids = [
        v6_at_clock(high, low),
        v6_at_clock(high - 9, low),
        v6_at_clock(high, low),
      ]

      // Assert
      out_of_order(uuids)
      |> should
      |> be_equal(0)
      |> or_fail_with("Expected 0 neighbours out of order")
    }),
    it("v1 gets a later time than a v6 when the clock goes back", fn() {
      // Arrange
      let #(high, low) = gregorian_now()
      let first = v6_at_clock(high, low)

      // Act
      let second = v1_at_clock(high - 9, low)

      // Assert
      case unix_milliseconds(first), unix_milliseconds(second) {
        Some(a), Some(b) -> b >= a
        None, None | None, Some(_) | Some(_), None -> False
      }
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the v1 time at or after the v6 time")
    }),
  ]
}

fn field_tests() -> List(UnitNode) {
  [
    group("v7", [
      it("has its version", fn() {
        // Act
        let found = version(v7())

        // Assert
        found
        |> should
        |> be_equal(V7)
        |> or_fail_with("Expected V7")
      }),
      it("has the variant Rfc", fn() {
        // Act
        let found = variant(v7())

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
      it("has a time within one second of the clock", fn() {
        // Arrange
        let now = system_time_milliseconds()

        // Act
        let found = unix_milliseconds(v7())

        // Assert
        found
        |> option.map(fn(milliseconds) {
          absolute_value(milliseconds - now) < 1000
        })
        |> should
        |> be_equal(Some(True))
        |> or_fail_with("Expected a time within one second of the clock")
      }),
    ]),
    group("v6", [
      it("has its version", fn() {
        // Act
        let found = version(v6())

        // Assert
        found
        |> should
        |> be_equal(V6)
        |> or_fail_with("Expected V6")
      }),
      it("has the variant Rfc", fn() {
        // Act
        let found = variant(v6())

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
      it("has a time within one second of the clock", fn() {
        // Arrange
        let now = system_time_milliseconds()

        // Act
        let found = unix_milliseconds(v6())

        // Assert
        found
        |> option.map(fn(milliseconds) {
          absolute_value(milliseconds - now) < 1000
        })
        |> should
        |> be_equal(Some(True))
        |> or_fail_with("Expected a time within one second of the clock")
      }),
    ]),
    group("v1", [
      it("has its version", fn() {
        // Act
        let found = version(v1())

        // Assert
        found
        |> should
        |> be_equal(V1)
        |> or_fail_with("Expected V1")
      }),
      it("has the variant Rfc", fn() {
        // Act
        let found = variant(v1())

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
      it("has a time within one second of the clock", fn() {
        // Arrange
        let now = system_time_milliseconds()

        // Act
        let found = unix_milliseconds(v1())

        // Assert
        found
        |> option.map(fn(milliseconds) {
          absolute_value(milliseconds - now) < 1000
        })
        |> should
        |> be_equal(Some(True))
        |> or_fail_with("Expected a time within one second of the clock")
      }),
    ]),
    it("the node of v1 has the multicast bit", fn() {
      // Act
      let found = node(v1())

      // Assert
      found
      |> option.map(bitwise_and(_, 0x010000000000))
      |> should
      |> be_equal(Some(0x010000000000))
      |> or_fail_with("Expected the multicast bit")
    }),
    it("1,000 v6 UUIDs all have the multicast bit", fn() {
      // Arrange
      let nodes = make_many(fn() { node(v6()) }, 1000)

      // Act
      let found =
        count(nodes, fn(found) {
          case found {
            Some(value) -> bitwise_and(value, 0x010000000000) != 0
            None -> False
          }
        })

      // Assert
      found |> should |> be_equal(1000) |> or_fail_with("Expected 1,000")
    }),
    it("1,000 v6 UUIDs have about 1,000 different nodes", fn() {
      // Arrange
      let nodes = make_many(fn() { node(v6()) }, 1000)

      // Act
      let different = unique_count(nodes)

      // Assert
      different
      |> should
      |> be_equal(1000)
      |> or_fail_with("Expected 1,000 different nodes")
    }),
    it("1,000 v1 UUIDs share one node", fn() {
      // Arrange
      let nodes = make_many(fn() { node(v1()) }, 1000)

      // Act
      let different = unique_count(nodes)

      // Assert
      different |> should |> be_equal(1) |> or_fail_with("Expected 1 node")
    }),
  ]
}

fn state_tests() -> List(UnitNode) {
  [
    it("a lost exchange tries again from the value that won", fn() {
      // Act
      let found = advance_from_stale_value()

      // Assert
      found |> should |> be_equal(11) |> or_fail_with("Expected 11")
    }),
    it("a second init keeps the state", fn() {
      // Act
      let kept = init_keeps_state()

      // Assert
      kept |> should |> be_equal(True) |> or_fail_with("Expected True")
    }),
  ]
}

/// The wall clock as 100 ns steps from 1582-10-15: the high 28 bits and the
/// low 32 bits.
@external(erlang, "dream_uuid_ffi", "gregorian_clock")
fn gregorian_now() -> #(Int, Int)

@external(erlang, "dream_uuid_test_ffi", "advance_from_stale_value")
fn advance_from_stale_value() -> Int

@external(erlang, "dream_uuid_test_ffi", "init_keeps_state")
fn init_keeps_state() -> Bool
