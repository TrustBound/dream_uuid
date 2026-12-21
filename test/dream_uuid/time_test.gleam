//// The time fields: milliseconds, seconds and nanoseconds, the clock
//// sequence and the node, and `None` for each UUID that has no time.

import dream_test/matchers.{be_equal, be_none, be_some, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  build_v1, build_v6, build_v7, get_clock_sequence, get_unix_milliseconds,
  get_unix_seconds_and_nanoseconds, max, namespace_dns, nil, node, parse_bytes,
  v3, v4,
}
import fixtures/required_uuid.{require_uuid}

/// The count of 100 ns steps from 1582-10-15 to 1970-01-01.
const unix_epoch = <<0x01B21DD2:28, 0x13814000:32>>

/// One step before the Unix epoch.
const before_unix_epoch = <<0x01B21DD2:28, 0x13813FFF:32>>

/// One step after the Unix epoch.
const after_unix_epoch = <<0x01B21DD2:28, 0x13814001:32>>

pub fn tests() -> TestSuite {
  describe("the time fields", [
    group("reading the time in milliseconds", milliseconds_tests()),
    group("reading the time in seconds and nanoseconds", seconds_tests()),
    group("UUIDs that carry no time", no_time_tests()),
  ])
}

fn milliseconds_tests() -> List(UnitNode) {
  [
    it(
      "reads the start of the Gregorian calendar in a version 1 UUID as negative milliseconds",
      fn() {
        // Arrange
        let uuid = require_uuid(build_v1(<<0:60>>, 0, 0))

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(-12_219_292_800_000)
        |> or_fail_with("Expected Some(-12219292800000)")
      },
    ),
    it(
      "reads the start of the Gregorian calendar in a version 6 UUID as negative milliseconds",
      fn() {
        // Arrange
        let uuid = require_uuid(build_v6(<<0:60>>, 0, 0))

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(-12_219_292_800_000)
        |> or_fail_with("Expected Some(-12219292800000)")
      },
    ),
    it("reads a version 1 UUID at the start of 1970 as 0 milliseconds", fn() {
      // Arrange
      let uuid = require_uuid(build_v1(unix_epoch, 0, 0))

      // Act
      let found = get_unix_milliseconds(uuid)

      // Assert
      found
      |> should
      |> be_some()
      |> be_equal(0)
      |> or_fail_with("Expected Some(0)")
    }),
    it("reads a time just before 1970 as one millisecond before", fn() {
      // Arrange
      let uuid = require_uuid(build_v1(before_unix_epoch, 0, 0))

      // Act
      let found = get_unix_milliseconds(uuid)

      // Assert
      found
      |> should
      |> be_some()
      |> be_equal(-1)
      |> or_fail_with("Expected Some(-1)")
    }),
    it("reads a version 6 time just after 1970 as 0 milliseconds", fn() {
      // Arrange
      let uuid = require_uuid(build_v6(after_unix_epoch, 0, 0))

      // Act
      let found = get_unix_milliseconds(uuid)

      // Assert
      found
      |> should
      |> be_some()
      |> be_equal(0)
      |> or_fail_with("Expected Some(0)")
    }),
    it("reads the latest time a version 1 UUID can hold", fn() {
      // Arrange
      let uuid = require_uuid(build_v1(<<-1:60>>, 0, 0))

      // Act
      let found = get_unix_milliseconds(uuid)

      // Assert
      found
      |> should
      |> be_some()
      |> be_equal(103_072_857_660_684)
      |> or_fail_with("Expected Some(103072857660684)")
    }),
    it("reads a time-ordered UUID at the start of 1970 as 0 milliseconds", fn() {
      // Arrange
      let uuid = require_uuid(build_v7(0, 0, <<0:62>>))

      // Act
      let found = get_unix_milliseconds(uuid)

      // Assert
      found
      |> should
      |> be_some()
      |> be_equal(0)
      |> or_fail_with("Expected Some(0)")
    }),
    it(
      "reads the milliseconds of a time-ordered UUID back as they were given",
      fn() {
        // Arrange
        let uuid = require_uuid(build_v7(1_645_557_742_123, 0, <<0:62>>))

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(1_645_557_742_123)
        |> or_fail_with("Expected Some(1645557742123)")
      },
    ),
  ]
}

fn seconds_tests() -> List(UnitNode) {
  [
    it(
      "reads the start of the Gregorian calendar in a version 1 UUID as negative seconds",
      fn() {
        // Arrange
        let uuid = require_uuid(build_v1(<<0:60>>, 0, 0))

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(#(-12_219_292_800, 0))
        |> or_fail_with("Expected Some(#(-12219292800, 0))")
      },
    ),
    it(
      "reads a version 1 UUID at the start of 1970 as 0 seconds and 0 nanoseconds",
      fn() {
        // Arrange
        let uuid = require_uuid(build_v1(unix_epoch, 0, 0))

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(#(0, 0))
        |> or_fail_with("Expected Some(#(0, 0))")
      },
    ),
    it(
      "reads a time 100 nanoseconds before 1970 as the second before, plus the rest",
      fn() {
        // Arrange
        let uuid = require_uuid(build_v1(before_unix_epoch, 0, 0))

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(#(-1, 999_999_900))
        |> or_fail_with("Expected Some(#(-1, 999999900))")
      },
    ),
    it("reads a version 6 time just after 1970 as 100 nanoseconds", fn() {
      // Arrange
      let uuid = require_uuid(build_v6(after_unix_epoch, 0, 0))

      // Act
      let found = get_unix_seconds_and_nanoseconds(uuid)

      // Assert
      found
      |> should
      |> be_some()
      |> be_equal(#(0, 100))
      |> or_fail_with("Expected Some(#(0, 100))")
    }),
    it("reads the latest time a version 1 UUID can hold", fn() {
      // Arrange
      let uuid = require_uuid(build_v1(<<-1:60>>, 0, 0))

      // Act
      let found = get_unix_seconds_and_nanoseconds(uuid)

      // Assert
      found
      |> should
      |> be_some()
      |> be_equal(#(103_072_857_660, 684_697_500))
      |> or_fail_with("Expected Some(#(103072857660, 684697500))")
    }),
    it(
      "reads the whole milliseconds of a time-ordered UUID as nanoseconds",
      fn() {
        // Arrange
        let uuid = require_uuid(build_v7(1_645_557_742_123, 0, <<0:62>>))

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(#(1_645_557_742, 123_000_000))
        |> or_fail_with("Expected Some(#(1645557742, 123000000))")
      },
    ),
  ]
}

fn no_time_tests() -> List(UnitNode) {
  [
    group("a time-ordered UUID", [
      it("has no clock sequence", fn() {
        // Arrange
        let uuid = require_uuid(build_v7(1_645_557_742_123, 0, <<0:62>>))

        // Act
        let found = get_clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no node", fn() {
        // Arrange
        let uuid = require_uuid(build_v7(1_645_557_742_123, 0, <<0:62>>))

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
    ]),
    group("the nil UUID", [
      it("has no time in milliseconds", fn() {
        // Arrange
        let uuid = nil

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no time in seconds and nanoseconds", fn() {
        // Arrange
        let uuid = nil

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no clock sequence", fn() {
        // Arrange
        let uuid = nil

        // Act
        let found = get_clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no node", fn() {
        // Arrange
        let uuid = nil

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
    ]),
    group("the max UUID", [
      it("has no time in milliseconds", fn() {
        // Arrange
        let uuid = max

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no time in seconds and nanoseconds", fn() {
        // Arrange
        let uuid = max

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no clock sequence", fn() {
        // Arrange
        let uuid = max

        // Act
        let found = get_clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no node", fn() {
        // Arrange
        let uuid = max

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
    ]),
    group("a name-based UUID using MD5", [
      it("has no time in milliseconds", fn() {
        // Arrange
        let uuid = v3(namespace_dns, "www.example.com")

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no time in seconds and nanoseconds", fn() {
        // Arrange
        let uuid = v3(namespace_dns, "www.example.com")

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no clock sequence", fn() {
        // Arrange
        let uuid = v3(namespace_dns, "www.example.com")

        // Act
        let found = get_clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no node", fn() {
        // Arrange
        let uuid = v3(namespace_dns, "www.example.com")

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
    ]),
    group("a random UUID", [
      it("has no time in milliseconds", fn() {
        // Arrange
        let uuid = v4()

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no time in seconds and nanoseconds", fn() {
        // Arrange
        let uuid = v4()

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no clock sequence", fn() {
        // Arrange
        let uuid = v4()

        // Act
        let found = get_clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no node", fn() {
        // Arrange
        let uuid = v4()

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
    ]),
    group("a UUID marked version 1 in the old NCS layout", [
      it("has no time in milliseconds", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 1:4, 0:76>>))

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no time in seconds and nanoseconds", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 1:4, 0:76>>))

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no clock sequence", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 1:4, 0:76>>))

        // Act
        let found = get_clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no node", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 1:4, 0:76>>))

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
    ]),
    group("a UUID marked version 6 in Microsoft's old layout", [
      it("has no time in milliseconds", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 6:4, 0:12, 6:3, 0:61>>))

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no time in seconds and nanoseconds", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 6:4, 0:12, 6:3, 0:61>>))

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no clock sequence", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 6:4, 0:12, 6:3, 0:61>>))

        // Act
        let found = get_clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no node", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 6:4, 0:12, 6:3, 0:61>>))

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
    ]),
    group("a UUID marked version 7 in the reserved layout", [
      it("has no time in milliseconds", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 7:4, 0:12, 7:3, 0:61>>))

        // Act
        let found = get_unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no time in seconds and nanoseconds", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 7:4, 0:12, 7:3, 0:61>>))

        // Act
        let found = get_unix_seconds_and_nanoseconds(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no clock sequence", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 7:4, 0:12, 7:3, 0:61>>))

        // Act
        let found = get_clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
      it("has no node", fn() {
        // Arrange
        let uuid = require_uuid(parse_bytes(<<0:48, 7:4, 0:12, 7:3, 0:61>>))

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_none()
        |> or_fail_with("Expected None")
      }),
    ]),
  ]
}
