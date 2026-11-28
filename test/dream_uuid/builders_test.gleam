//// The random generator v4, and the builders with their exact errors.

import dream_test/matchers.{
  be_equal, be_error, be_ok, have_length, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  ClockSequence, FieldOutOfRange, FieldWrongSize, GregorianTimestamp, Node,
  RandA, RandB, Rfc, SizeError, UnixMilliseconds, V4, V7, unix_milliseconds,
  v1_from, v4, v4_from, v6_from, v7_at, v7_from, v8, version,
}
import fixtures/make_many.{make_many}
import gleam/option.{Some}
import gleam/result
import matchers/all_have_variant.{all_have_variant}
import matchers/all_have_version.{all_have_version}
import matchers/be_all_different.{be_all_different}

const timestamp = <<0x1EC9414:28, 0xC232AB00:32>>

pub fn tests() -> TestSuite {
  describe("v4 and the builders", [
    group("v4", v4_tests()),
    group("sizes of v4_from and v8", size_tests()),
    group("v7_at", v7_at_tests()),
    group("field errors", field_tests()),
  ])
}

fn v4_tests() -> List(UnitNode) {
  [
    it("10,000 v4 UUIDs are all different", fn() {
      // Arrange
      let uuids = make_many(v4, 10_000)

      // Assert
      uuids
      |> should
      |> have_length(10_000)
      |> be_all_different()
      |> or_fail_with("Expected 10,000 different UUIDs")
    }),
    it("10,000 v4 UUIDs all have the version V4", fn() {
      // Arrange
      let uuids = make_many(v4, 10_000)

      // Assert
      uuids
      |> should
      |> all_have_version(V4)
      |> or_fail_with("Expected the version V4 for each UUID")
    }),
    it("10,000 v4 UUIDs all have the variant Rfc", fn() {
      // Arrange
      let uuids = make_many(v4, 10_000)

      // Assert
      uuids
      |> should
      |> all_have_variant(Rfc)
      |> or_fail_with("Expected the variant Rfc for each UUID")
    }),
  ]
}

fn size_tests() -> List(UnitNode) {
  [
    it("v4_from gives SizeError(128, 120)", fn() {
      // Act
      let result = v4_from(<<0:120>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(128, 120))
      |> or_fail_with("Expected SizeError(128, 120)")
    }),
    it("v4_from gives SizeError(128, 136)", fn() {
      // Act
      let result = v4_from(<<0:136>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(128, 136))
      |> or_fail_with("Expected SizeError(128, 136)")
    }),
    it("v8 gives SizeError(128, 120)", fn() {
      // Act
      let result = v8(<<0:120>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(128, 120))
      |> or_fail_with("Expected SizeError(128, 120)")
    }),
    it("v8 gives SizeError(128, 127)", fn() {
      // Act
      let result = v8(<<0:127>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(128, 127))
      |> or_fail_with("Expected SizeError(128, 127)")
    }),
  ]
}

fn v7_at_tests() -> List(UnitNode) {
  [
    it("v7_at keeps the time", fn() {
      // Act
      let found = v7_at(1_645_557_742_000) |> result.map(unix_milliseconds)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal(Some(1_645_557_742_000))
      |> or_fail_with("Expected Ok(Some(1645557742000))")
    }),
    it("v7_at gives the version V7", fn() {
      // Act
      let found = v7_at(0) |> result.map(version)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal(V7)
      |> or_fail_with("Expected Ok(V7)")
    }),
    it("v7_at takes the last millisecond of 48 bits", fn() {
      // Act
      let found = v7_at(0xFFFFFFFFFFFF) |> result.map(unix_milliseconds)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal(Some(0xFFFFFFFFFFFF))
      |> or_fail_with("Expected Ok(Some(0xFFFFFFFFFFFF))")
    }),
    it("v7_at(-1) gives FieldOutOfRange(UnixMilliseconds, -1)", fn() {
      // Act
      let result = v7_at(-1)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldOutOfRange(UnixMilliseconds, -1))
      |> or_fail_with("Expected FieldOutOfRange(UnixMilliseconds, -1)")
    }),
    it(
      "v7_at(2^48) gives FieldOutOfRange(UnixMilliseconds, 0x1000000000000)",
      fn() {
        // Act
        let result = v7_at(0x1000000000000)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldOutOfRange(UnixMilliseconds, 0x1000000000000))
        |> or_fail_with(
          "Expected FieldOutOfRange(UnixMilliseconds, 0x1000000000000)",
        )
      },
    ),
  ]
}

fn field_tests() -> List(UnitNode) {
  [
    it("v7_from with -1 ms gives FieldOutOfRange(UnixMilliseconds, -1)", fn() {
      // Act
      let result = v7_from(-1, 0, <<0x18C4DC0C:30, 0x0C07398F:32>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldOutOfRange(UnixMilliseconds, -1))
      |> or_fail_with("Expected FieldOutOfRange(UnixMilliseconds, -1)")
    }),
    it(
      "v7_from with -1 ms and rand_a out of range gives FieldOutOfRange(UnixMilliseconds, -1)",
      fn() {
        // Act
        let result = v7_from(-1, 0x1000, <<0x18C4DC0C:30, 0x0C07398F:32>>)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldOutOfRange(UnixMilliseconds, -1))
        |> or_fail_with("Expected FieldOutOfRange(UnixMilliseconds, -1)")
      },
    ),
    it("v7_from with rand_a 0x1000 gives FieldOutOfRange(RandA, 0x1000)", fn() {
      // Act
      let result = v7_from(0, 0x1000, <<0x18C4DC0C:30, 0x0C07398F:32>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldOutOfRange(RandA, 0x1000))
      |> or_fail_with("Expected FieldOutOfRange(RandA, 0x1000)")
    }),
    it(
      "v7_from with 61 bits of rand_b gives FieldWrongSize(RandB, 62, 61)",
      fn() {
        // Act
        let result = v7_from(0, 0, <<0:61>>)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldWrongSize(RandB, 62, 61))
        |> or_fail_with("Expected FieldWrongSize(RandB, 62, 61)")
      },
    ),
    it(
      "v1_from with 59 bits of time gives FieldWrongSize(GregorianTimestamp, 60, 59)",
      fn() {
        // Act
        let result = v1_from(<<0:59>>, 0, 0)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldWrongSize(GregorianTimestamp, 60, 59))
        |> or_fail_with("Expected FieldWrongSize(GregorianTimestamp, 60, 59)")
      },
    ),
    it(
      "v6_from with 64 bits of time gives FieldWrongSize(GregorianTimestamp, 60, 64)",
      fn() {
        // Act
        let result = v6_from(<<0:64>>, 0, 0)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldWrongSize(GregorianTimestamp, 60, 64))
        |> or_fail_with("Expected FieldWrongSize(GregorianTimestamp, 60, 64)")
      },
    ),
    it(
      "v1_from with the clock sequence 0x4000 gives FieldOutOfRange(ClockSequence, 0x4000)",
      fn() {
        // Act
        let result = v1_from(timestamp, 0x4000, 0)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldOutOfRange(ClockSequence, 0x4000))
        |> or_fail_with("Expected FieldOutOfRange(ClockSequence, 0x4000)")
      },
    ),
    it(
      "v6_from with the clock sequence -1 and the node -1 gives FieldOutOfRange(ClockSequence, -1)",
      fn() {
        // Act
        let result = v6_from(timestamp, -1, -1)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldOutOfRange(ClockSequence, -1))
        |> or_fail_with("Expected FieldOutOfRange(ClockSequence, -1)")
      },
    ),
    it(
      "v1_from with the node 2^48 gives FieldOutOfRange(Node, 0x1000000000000)",
      fn() {
        // Act
        let result = v1_from(timestamp, 0, 0x1000000000000)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldOutOfRange(Node, 0x1000000000000))
        |> or_fail_with("Expected FieldOutOfRange(Node, 0x1000000000000)")
      },
    ),
  ]
}
