//// The time fields: milliseconds, seconds and nanoseconds, the clock
//// sequence and the node, and `None` for each UUID that has no time.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  type Uuid, clock_sequence, from_bit_array, max, namespace_dns, nil, node,
  unix_milliseconds, unix_seconds_and_nanoseconds, v1_from, v3, v4, v6_from,
  v7_from,
}
import gleam/list.{flatten, map}
import gleam/option.{type Option, None, Some}
import gleam/result.{unwrap}
import gleam/string.{inspect}

/// The count of 100 ns steps from 1582-10-15 to 1970-01-01.
const unix_epoch = <<0x01B21DD2:28, 0x13814000:32>>

/// One step before the Unix epoch.
const before_unix_epoch = <<0x01B21DD2:28, 0x13813FFF:32>>

/// One step after the Unix epoch.
const after_unix_epoch = <<0x01B21DD2:28, 0x13814001:32>>

pub fn tests() -> TestSuite {
  describe("the time fields", [
    group("unix_milliseconds", milliseconds_tests()),
    group("unix_seconds_and_nanoseconds", seconds_tests()),
    group("no time", no_time_tests()),
  ])
}

fn v1(timestamp: BitArray) -> Uuid {
  unwrap(v1_from(timestamp, 0, 0), max)
}

fn v6(timestamp: BitArray) -> Uuid {
  unwrap(v6_from(timestamp, 0, 0), max)
}

fn v7(milliseconds: Int) -> Uuid {
  unwrap(v7_from(milliseconds, 0, <<0:62>>), max)
}

fn bytes(bits: BitArray) -> Uuid {
  unwrap(from_bit_array(bits), nil)
}

fn milliseconds_tests() -> List(UnitNode) {
  [
    #("v1 at 1582-10-15", v1(<<0:60>>), Some(-12_219_292_800_000)),
    #("v6 at 1582-10-15", v6(<<0:60>>), Some(-12_219_292_800_000)),
    #("v1 at the Unix epoch", v1(unix_epoch), Some(0)),
    #("v1 one step before the Unix epoch", v1(before_unix_epoch), Some(-1)),
    #("v6 one step after the Unix epoch", v6(after_unix_epoch), Some(0)),
    #(
      "v1 at the last step of 60 bits",
      v1(<<-1:60>>),
      Some(103_072_857_660_684),
    ),
    #("v7 at 0", v7(0), Some(0)),
    #("v7 at 1645557742123", v7(1_645_557_742_123), Some(1_645_557_742_123)),
  ]
  |> map(fn(example) {
    let #(name, uuid, expected) = example
    time_test(name, unix_milliseconds, uuid, expected)
  })
}

fn seconds_tests() -> List(UnitNode) {
  [
    #("v1 at 1582-10-15", v1(<<0:60>>), Some(#(-12_219_292_800, 0))),
    #("v1 at the Unix epoch", v1(unix_epoch), Some(#(0, 0))),
    #(
      "v1 one step before the Unix epoch",
      v1(before_unix_epoch),
      Some(#(-1, 999_999_900)),
    ),
    #("v6 one step after the Unix epoch", v6(after_unix_epoch), Some(#(0, 100))),
    #(
      "v1 at the last step of 60 bits",
      v1(<<-1:60>>),
      Some(#(103_072_857_660, 684_697_500)),
    ),
    #(
      "v7 at 1645557742123",
      v7(1_645_557_742_123),
      Some(#(1_645_557_742, 123_000_000)),
    ),
  ]
  |> map(fn(example) {
    let #(name, uuid, expected) = example
    time_test(name, unix_seconds_and_nanoseconds, uuid, expected)
  })
}

fn no_time_tests() -> List(UnitNode) {
  let others = [
    #("nil", nil),
    #("max", max),
    #("a v3 UUID", v3(namespace_dns, "www.example.com")),
    #("a v4 UUID", v4()),
    #("a version 1 nibble with the variant Ncs", bytes(<<0:48, 1:4, 0:76>>)),
    #(
      "a version 6 nibble with the variant Microsoft",
      bytes(<<0:48, 6:4, 0:12, 6:3, 0:61>>),
    ),
    #(
      "a version 7 nibble with the variant Future",
      bytes(<<0:48, 7:4, 0:12, 7:3, 0:61>>),
    ),
  ]
  let v7_uuid = #("a v7 UUID", v7(1_645_557_742_123))
  flatten([
    map(others, fn(example) {
      let #(name, uuid) = example
      time_test(name, unix_milliseconds, uuid, None)
    }),
    map(others, fn(example) {
      let #(name, uuid) = example
      time_test(name, unix_seconds_and_nanoseconds, uuid, None)
    }),
    map([v7_uuid, ..others], fn(example) {
      let #(name, uuid) = example
      group(name, [
        it("has no clock sequence", fn() {
          // Act
          let found = clock_sequence(uuid)

          // Assert
          found |> should |> be_equal(None) |> or_fail_with("Expected None")
        }),
        it("has no node", fn() {
          // Act
          let found = node(uuid)

          // Assert
          found |> should |> be_equal(None) |> or_fail_with("Expected None")
        }),
      ])
    }),
  ])
}

fn time_test(
  name: String,
  read: fn(Uuid) -> Option(a),
  uuid: Uuid,
  expected: Option(a),
) -> UnitNode {
  it(name <> " gives " <> inspect(expected), fn() {
    // Act
    let found = read(uuid)

    // Assert
    found
    |> should
    |> be_equal(expected)
    |> or_fail_with("Expected " <> inspect(expected))
  })
}
