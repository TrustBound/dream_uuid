//// The order of v7, v1 and v6: bursts, 16 processes at the same time, a
//// clock that goes back, and the shared state of the Erlang side.

import dream_test/matchers.{
  be_between, be_equal, be_some, be_true, have_length, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  Rfc, V1, V6, V7, create_v1_at_clock, create_v6_at_clock, create_v7_at_clock,
  get_unix_milliseconds, node, v1, v6, v7, variant, version,
}
import fixtures/make_in_processes.{make_in_processes}
import fixtures/make_many.{make_many}
import fixtures/system_time_milliseconds.{system_time_milliseconds}
import gleam/list.{flatten}
import matchers/all_have_multicast_node.{all_have_multicast_node}
import matchers/be_all_different.{be_all_different}
import matchers/be_all_the_same.{be_all_the_same}
import matchers/be_ascending.{be_ascending}
import matchers/be_each_ascending.{be_each_ascending}
import matchers/have_multicast_node.{have_multicast_node}
import matchers/have_time_at_or_after.{have_time_at_or_after}

pub fn tests() -> TestSuite {
  describe("the order of time-based UUIDs", [
    group("time-ordered UUIDs", [
      it(
        "100,000 time-ordered UUIDs from one process come out in ascending order",
        fn() {
          // Act
          let uuids = make_many(v7, 100_000)

          // Assert
          uuids
          |> should
          |> be_ascending()
          |> or_fail_with("Expected each v7 UUID after the one before it")
        },
      ),
      it(
        "many processes making time-ordered UUIDs at once never make the same one",
        fn() {
          // Arrange
          let lists = make_in_processes(v7, 16, 20_000)

          // Act
          let actual_value = flatten(lists)

          // Assert
          actual_value
          |> should
          |> have_length(320_000)
          |> be_all_different()
          |> or_fail_with("Expected 320,000 different UUIDs")
        },
      ),
      it(
        "each of many processes making time-ordered UUIDs sees its own UUIDs ascend",
        fn() {
          // Act
          let lists = make_in_processes(v7, 16, 20_000)

          // Assert
          lists
          |> should
          |> have_length(16)
          |> be_each_ascending()
          |> or_fail_with("Expected 16 ascending lists")
        },
      ),
    ]),
    group("version 6 UUIDs", [
      it(
        "100,000 version 6 UUIDs from one process come out in ascending order",
        fn() {
          // Act
          let uuids = make_many(v6, 100_000)

          // Assert
          uuids
          |> should
          |> be_ascending()
          |> or_fail_with("Expected each v6 UUID after the one before it")
        },
      ),
      it(
        "many processes making version 6 UUIDs at once never make the same one",
        fn() {
          // Arrange
          let lists = make_in_processes(v6, 16, 20_000)

          // Act
          let actual_value = flatten(lists)

          // Assert
          actual_value
          |> should
          |> have_length(320_000)
          |> be_all_different()
          |> or_fail_with("Expected 320,000 different UUIDs")
        },
      ),
      it(
        "each of many processes making version 6 UUIDs sees its own UUIDs ascend",
        fn() {
          // Act
          let lists = make_in_processes(v6, 16, 20_000)

          // Assert
          lists
          |> should
          |> have_length(16)
          |> be_each_ascending()
          |> or_fail_with("Expected 16 ascending lists")
        },
      ),
    ]),
    group("version 1 and version 6 UUIDs together", [
      it(
        "100,000 version 1 and version 6 UUIDs from one process are all different",
        fn() {
          // Act
          let uuids = flatten(make_many(fn() { [v1(), v6()] }, 50_000))

          // Assert
          uuids
          |> should
          |> have_length(100_000)
          |> be_all_different()
          |> or_fail_with("Expected 100,000 different UUIDs")
        },
      ),
      it(
        "many processes making version 1 UUIDs at once never make the same one",
        fn() {
          // Arrange
          let lists = make_in_processes(v1, 16, 20_000)

          // Act
          let actual_value = flatten(lists)

          // Assert
          actual_value
          |> should
          |> have_length(320_000)
          |> be_all_different()
          |> or_fail_with("Expected 320,000 different UUIDs")
        },
      ),
    ]),
    group("a system clock that goes back", rollback_tests()),
    group("the fields of new UUIDs", field_tests()),
    group("the state shared between processes", state_tests()),
  ])
}

fn rollback_tests() -> List(UnitNode) {
  [
    it(
      "time-ordered UUIDs keep their order when the system clock goes back",
      fn() {
        // Arrange
        let now = system_time_milliseconds()

        // Act
        let uuids = [
          create_v7_at_clock(now, 0),
          create_v7_at_clock(now - 3_600_000, 0),
          create_v7_at_clock(now, 0),
        ]

        // Assert
        uuids
        |> should
        |> be_ascending()
        |> or_fail_with("Expected each v7 UUID after the one before it")
      },
    ),
    it(
      "version 1 and version 6 UUIDs keep their order when the system clock goes back",
      fn() {
        // Arrange
        let #(high, low) = gregorian_now()

        // Act
        // 9 times 2^32 steps of 100 ns is about 64 minutes.
        let uuids = [
          create_v6_at_clock(high, low),
          create_v6_at_clock(high - 9, low),
          create_v6_at_clock(high, low),
        ]

        // Assert
        uuids
        |> should
        |> be_ascending()
        |> or_fail_with("Expected each v6 UUID after the one before it")
      },
    ),
    it(
      "a version 1 UUID gets a later time than a version 6 UUID when the system clock goes back",
      fn() {
        // Arrange
        let #(high, low) = gregorian_now()
        let first = create_v6_at_clock(high, low)

        // Act
        let second = create_v1_at_clock(high - 9, low)

        // Assert
        second
        |> should
        |> have_time_at_or_after(first)
        |> or_fail_with("Expected the v1 time at or after the v6 time")
      },
    ),
  ]
}

fn field_tests() -> List(UnitNode) {
  [
    group("a time-ordered UUID", [
      it("reports its version", fn() {
        // Act
        let found = version(v7())

        // Assert
        found
        |> should
        |> be_equal(V7)
        |> or_fail_with("Expected V7")
      }),
      it("uses the standard layout", fn() {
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
        let found = get_unix_milliseconds(v7())

        // Assert
        found
        |> should
        |> be_some()
        |> be_between(now - 1000, now + 1000)
        |> or_fail_with("Expected a time within one second of the clock")
      }),
    ]),
    group("a version 6 UUID", [
      it("reports its version", fn() {
        // Act
        let found = version(v6())

        // Assert
        found
        |> should
        |> be_equal(V6)
        |> or_fail_with("Expected V6")
      }),
      it("uses the standard layout", fn() {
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
        let found = get_unix_milliseconds(v6())

        // Assert
        found
        |> should
        |> be_some()
        |> be_between(now - 1000, now + 1000)
        |> or_fail_with("Expected a time within one second of the clock")
      }),
    ]),
    group("a version 1 UUID", [
      it("reports its version", fn() {
        // Act
        let found = version(v1())

        // Assert
        found
        |> should
        |> be_equal(V1)
        |> or_fail_with("Expected V1")
      }),
      it("uses the standard layout", fn() {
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
        let found = get_unix_milliseconds(v1())

        // Assert
        found
        |> should
        |> be_some()
        |> be_between(now - 1000, now + 1000)
        |> or_fail_with("Expected a time within one second of the clock")
      }),
    ]),
    it("a version 1 UUID does not expose the machine's network address", fn() {
      // Act
      let actual_value = v1()

      // Assert
      actual_value
      |> should
      |> have_multicast_node()
      |> or_fail_with("Expected the multicast bit")
    }),
    it("version 6 UUIDs do not expose the machine's network address", fn() {
      // Act
      let uuids = make_many(v6, 1000)

      // Assert
      uuids
      |> should
      |> all_have_multicast_node()
      |> or_fail_with("Expected the multicast bit in each node")
    }),
    it("1,000 version 6 UUIDs have 1,000 different nodes", fn() {
      // Act
      let nodes = make_many(fn() { node(v6()) }, 1000)

      // Assert
      nodes
      |> should
      |> have_length(1000)
      |> be_all_different()
      |> or_fail_with("Expected 1,000 different nodes")
    }),
    it("1,000 version 1 UUIDs share one node", fn() {
      // Act
      let nodes = make_many(fn() { node(v1()) }, 1000)

      // Assert
      nodes
      |> should
      |> be_all_the_same()
      |> or_fail_with("Expected one node")
    }),
  ]
}

fn state_tests() -> List(UnitNode) {
  [
    it(
      "a process that loses the race for the next time tries again from the winner's value",
      fn() {
        // Act
        let found = advance_from_stale_value()

        // Assert
        found |> should |> be_equal(11) |> or_fail_with("Expected 11")
      },
    ),
    it("starting the package a second time keeps the state", fn() {
      // Act
      let kept = init_keeps_state()

      // Assert
      kept |> should |> be_true() |> or_fail_with("Expected True")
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
