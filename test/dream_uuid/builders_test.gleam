//// The random generator v4, and the builders with their exact errors.

import dream_test/matchers.{
  be_equal, be_error, be_ok, have_length, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  ClockSequence, FieldOutOfRange, FieldWrongSize, GregorianTimestamp, Node,
  RandA, RandB, Rfc, SizeError, UnixMilliseconds, V4, V7, build_v1, build_v4,
  build_v6, build_v7, create_v7_at, get_unix_milliseconds, v4, v8, version,
}
import fixtures/make_many.{make_many}
import gleam/option.{Some}
import gleam/result
import matchers/all_have_variant.{all_have_variant}
import matchers/all_have_version.{all_have_version}
import matchers/be_all_different.{be_all_different}

const timestamp = <<0x1EC9414:28, 0xC232AB00:32>>

pub fn tests() -> TestSuite {
  describe("making a UUID", [
    group("a random UUID", v4_tests()),
    group("making a UUID from bytes you supply", size_tests()),
    group("making a time-ordered UUID at a given time", v7_at_tests()),
    group("building a UUID from fields", field_tests()),
  ])
}

fn v4_tests() -> List(UnitNode) {
  [
    it("never makes the same random UUID twice", fn() {
      // Act
      let uuids = make_many(v4, 10_000)

      // Assert
      uuids
      |> should
      |> have_length(10_000)
      |> be_all_different()
      |> or_fail_with("Expected 10,000 different UUIDs")
    }),
    it("reports every random UUID as version 4", fn() {
      // Act
      let uuids = make_many(v4, 10_000)

      // Assert
      uuids
      |> should
      |> all_have_version(V4)
      |> or_fail_with("Expected the version V4 for each UUID")
    }),
    it("gives every random UUID the standard layout", fn() {
      // Act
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
    it("refuses 15 bytes, because a UUID is 16", fn() {
      // Act
      let result = build_v4(<<0:120>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(128, 120))
      |> or_fail_with("Expected SizeError(128, 120)")
    }),
    it("refuses 17 bytes, because a UUID is 16", fn() {
      // Act
      let result = build_v4(<<0:136>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(128, 136))
      |> or_fail_with("Expected SizeError(128, 136)")
    }),
    it("refuses a custom UUID of 15 bytes, because a UUID is 16", fn() {
      // Act
      let result = v8(<<0:120>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(128, 120))
      |> or_fail_with("Expected SizeError(128, 120)")
    }),
    it("refuses a custom UUID that is one bit short", fn() {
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
    it("keeps the time you give it", fn() {
      // Act
      let found =
        create_v7_at(1_645_557_742_000) |> result.map(get_unix_milliseconds)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal(Some(1_645_557_742_000))
      |> or_fail_with("Expected Ok(Some(1645557742000))")
    }),
    it("makes a UUID that reports version 7", fn() {
      // Act
      let found = create_v7_at(0) |> result.map(version)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal(V7)
      |> or_fail_with("Expected Ok(V7)")
    }),
    it("accepts the latest time that fits in 48 bits", fn() {
      // Act
      let found =
        create_v7_at(0xFFFFFFFFFFFF) |> result.map(get_unix_milliseconds)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal(Some(0xFFFFFFFFFFFF))
      |> or_fail_with("Expected Ok(Some(0xFFFFFFFFFFFF))")
    }),
    it("refuses a time before 1970", fn() {
      // Act
      let result = create_v7_at(-1)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldOutOfRange(UnixMilliseconds, -1))
      |> or_fail_with("Expected FieldOutOfRange(UnixMilliseconds, -1)")
    }),
    it("refuses a time too late to fit in 48 bits", fn() {
      // Act
      let result = create_v7_at(0x1000000000000)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldOutOfRange(UnixMilliseconds, 0x1000000000000))
      |> or_fail_with(
        "Expected FieldOutOfRange(UnixMilliseconds, 0x1000000000000)",
      )
    }),
  ]
}

fn field_tests() -> List(UnitNode) {
  [
    it("refuses a time before 1970 when building from fields", fn() {
      // Act
      let result = build_v7(-1, 0, <<0x18C4DC0C:30, 0x0C07398F:32>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldOutOfRange(UnixMilliseconds, -1))
      |> or_fail_with("Expected FieldOutOfRange(UnixMilliseconds, -1)")
    }),
    it(
      "names the time as the problem when the time and the random part are both wrong",
      fn() {
        // Act
        let result = build_v7(-1, 0x1000, <<0x18C4DC0C:30, 0x0C07398F:32>>)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldOutOfRange(UnixMilliseconds, -1))
        |> or_fail_with("Expected FieldOutOfRange(UnixMilliseconds, -1)")
      },
    ),
    it("refuses a first random part that does not fit in 12 bits", fn() {
      // Act
      let result = build_v7(0, 0x1000, <<0x18C4DC0C:30, 0x0C07398F:32>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldOutOfRange(RandA, 0x1000))
      |> or_fail_with("Expected FieldOutOfRange(RandA, 0x1000)")
    }),
    it("refuses a second random part that is one bit short", fn() {
      // Act
      let result = build_v7(0, 0, <<0:61>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldWrongSize(RandB, 62, 61))
      |> or_fail_with("Expected FieldWrongSize(RandB, 62, 61)")
    }),
    it("refuses a version 1 time that is one bit short", fn() {
      // Act
      let result = build_v1(<<0:59>>, 0, 0)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldWrongSize(GregorianTimestamp, 60, 59))
      |> or_fail_with("Expected FieldWrongSize(GregorianTimestamp, 60, 59)")
    }),
    it("refuses a version 6 time that is four bits too long", fn() {
      // Act
      let result = build_v6(<<0:64>>, 0, 0)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldWrongSize(GregorianTimestamp, 60, 64))
      |> or_fail_with("Expected FieldWrongSize(GregorianTimestamp, 60, 64)")
    }),
    it("refuses a version 1 clock sequence that does not fit in 14 bits", fn() {
      // Act
      let result = build_v1(timestamp, 0x4000, 0)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldOutOfRange(ClockSequence, 0x4000))
      |> or_fail_with("Expected FieldOutOfRange(ClockSequence, 0x4000)")
    }),
    it(
      "reports the bad clock sequence first when a version 6 clock sequence and node are both negative",
      fn() {
        // Act
        let result = build_v6(timestamp, -1, -1)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(FieldOutOfRange(ClockSequence, -1))
        |> or_fail_with("Expected FieldOutOfRange(ClockSequence, -1)")
      },
    ),
    it("refuses a version 1 node that does not fit in 48 bits", fn() {
      // Act
      let result = build_v1(timestamp, 0, 0x1000000000000)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(FieldOutOfRange(Node, 0x1000000000000))
      |> or_fail_with("Expected FieldOutOfRange(Node, 0x1000000000000)")
    }),
  ]
}
