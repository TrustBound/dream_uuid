//// The type and its bytes: the sizes, each version nibble, each variant,
//// the fixed values, the order and random round trips.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  type Uuid, Future, Microsoft, Ncs, Rfc, SizeError, Unknown, V1, V2, V3, V4, V5,
  V6, V7, V8, equal, from_bit_array, is_max, is_nil, max, nil, to_bit_array, v4,
  variant, version,
}
import dream_uuid/support.{new_seed, random_blocks}
import gleam/bit_array
import gleam/int.{to_string}
import gleam/io.{println}
import gleam/list.{append, count, drop, take, zip}
import gleam/order.{Eq, Gt, Lt}
import gleam/result.{unwrap}

pub fn tests() -> TestSuite {
  describe("the type and its bytes", [
    group("sizes", size_tests()),
    group("version nibbles", nibble_tests()),
    group("variants", variant_tests()),
    group("fixed values", fixed_value_tests()),
    group("order", order_tests()),
    group("random round trips", round_trip_tests()),
  ])
}

fn size_tests() -> List(UnitNode) {
  [
    it("refuses 0 bits", fn() {
      // Act
      let result = from_bit_array(<<>>)

      // Assert
      result
      |> should
      |> be_equal(Error(SizeError(expected_bits: 128, bits: 0)))
      |> or_fail_with("Expected SizeError(128, 0)")
    }),
    it("refuses 120 bits", fn() {
      // Act
      let result = from_bit_array(<<0:size(120)>>)

      // Assert
      result
      |> should
      |> be_equal(Error(SizeError(expected_bits: 128, bits: 120)))
      |> or_fail_with("Expected SizeError(128, 120)")
    }),
    it("refuses 136 bits", fn() {
      // Act
      let result = from_bit_array(<<0:size(136)>>)

      // Assert
      result
      |> should
      |> be_equal(Error(SizeError(expected_bits: 128, bits: 136)))
      |> or_fail_with("Expected SizeError(128, 136)")
    }),
    it("refuses 127 bits", fn() {
      // Act
      let result = from_bit_array(<<0:size(127)>>)

      // Assert
      result
      |> should
      |> be_equal(Error(SizeError(expected_bits: 128, bits: 127)))
      |> or_fail_with("Expected SizeError(128, 127)")
    }),
    it("refuses 129 bits", fn() {
      // Act
      let result = from_bit_array(<<0:size(129)>>)

      // Assert
      result
      |> should
      |> be_equal(Error(SizeError(expected_bits: 128, bits: 129)))
      |> or_fail_with("Expected SizeError(128, 129)")
    }),
  ]
}

fn nibble_tests() -> List(UnitNode) {
  [
    group("the nibble 0", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 0:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives Unknown(0)", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 0:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(0))
        |> or_fail_with("Expected Unknown(0)")
      }),
    ]),
    group("the nibble 1", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 1:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives V1", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 1:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V1)
        |> or_fail_with("Expected V1")
      }),
    ]),
    group("the nibble 2", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 2:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives V2", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 2:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V2)
        |> or_fail_with("Expected V2")
      }),
    ]),
    group("the nibble 3", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 3:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives V3", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 3:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V3)
        |> or_fail_with("Expected V3")
      }),
    ]),
    group("the nibble 4", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 4:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives V4", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 4:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V4)
        |> or_fail_with("Expected V4")
      }),
    ]),
    group("the nibble 5", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 5:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives V5", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 5:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V5)
        |> or_fail_with("Expected V5")
      }),
    ]),
    group("the nibble 6", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 6:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives V6", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 6:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V6)
        |> or_fail_with("Expected V6")
      }),
    ]),
    group("the nibble 7", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 7:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives V7", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 7:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V7)
        |> or_fail_with("Expected V7")
      }),
    ]),
    group("the nibble 8", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 8:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives V8", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 8:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V8)
        |> or_fail_with("Expected V8")
      }),
    ]),
    group("the nibble 9", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 9:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives Unknown(9)", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 9:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(9))
        |> or_fail_with("Expected Unknown(9)")
      }),
    ]),
    group("the nibble 10", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 10:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives Unknown(10)", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 10:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(10))
        |> or_fail_with("Expected Unknown(10)")
      }),
    ]),
    group("the nibble 11", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 11:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives Unknown(11)", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 11:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(11))
        |> or_fail_with("Expected Unknown(11)")
      }),
    ]),
    group("the nibble 12", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 12:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives Unknown(12)", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 12:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(12))
        |> or_fail_with("Expected Unknown(12)")
      }),
    ]),
    group("the nibble 13", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 13:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives Unknown(13)", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 13:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(13))
        |> or_fail_with("Expected Unknown(13)")
      }),
    ]),
    group("the nibble 14", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 14:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives Unknown(14)", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 14:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(14))
        |> or_fail_with("Expected Unknown(14)")
      }),
    ]),
    group("the nibble 15", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 15:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives Unknown(15)", fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, 15:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(15))
        |> or_fail_with("Expected Unknown(15)")
      }),
    ]),
  ]
}

fn variant_tests() -> List(UnitNode) {
  [
    it("the bits 0 give Ncs", fn() {
      // Arrange
      let uuid = unwrap(from_bit_array(<<0:64, 0:3, 0:61>>), max)

      // Act
      let found = variant(uuid)

      // Assert
      found
      |> should
      |> be_equal(Ncs)
      |> or_fail_with("Expected Ncs")
    }),
    it("the bits 1 give Ncs", fn() {
      // Arrange
      let uuid = unwrap(from_bit_array(<<0:64, 1:3, 0:61>>), max)

      // Act
      let found = variant(uuid)

      // Assert
      found
      |> should
      |> be_equal(Ncs)
      |> or_fail_with("Expected Ncs")
    }),
    it("the bits 10 give Ncs", fn() {
      // Arrange
      let uuid = unwrap(from_bit_array(<<0:64, 2:3, 0:61>>), max)

      // Act
      let found = variant(uuid)

      // Assert
      found
      |> should
      |> be_equal(Ncs)
      |> or_fail_with("Expected Ncs")
    }),
    it("the bits 11 give Ncs", fn() {
      // Arrange
      let uuid = unwrap(from_bit_array(<<0:64, 3:3, 0:61>>), max)

      // Act
      let found = variant(uuid)

      // Assert
      found
      |> should
      |> be_equal(Ncs)
      |> or_fail_with("Expected Ncs")
    }),
    it("the bits 100 give Rfc", fn() {
      // Arrange
      let uuid = unwrap(from_bit_array(<<0:64, 4:3, 0:61>>), max)

      // Act
      let found = variant(uuid)

      // Assert
      found
      |> should
      |> be_equal(Rfc)
      |> or_fail_with("Expected Rfc")
    }),
    it("the bits 101 give Rfc", fn() {
      // Arrange
      let uuid = unwrap(from_bit_array(<<0:64, 5:3, 0:61>>), max)

      // Act
      let found = variant(uuid)

      // Assert
      found
      |> should
      |> be_equal(Rfc)
      |> or_fail_with("Expected Rfc")
    }),
    it("the bits 110 give Microsoft", fn() {
      // Arrange
      let uuid = unwrap(from_bit_array(<<0:64, 6:3, 0:61>>), max)

      // Act
      let found = variant(uuid)

      // Assert
      found
      |> should
      |> be_equal(Microsoft)
      |> or_fail_with("Expected Microsoft")
    }),
    it("the bits 111 give Future", fn() {
      // Arrange
      let uuid = unwrap(from_bit_array(<<0:64, 7:3, 0:61>>), max)

      // Act
      let found = variant(uuid)

      // Assert
      found
      |> should
      |> be_equal(Future)
      |> or_fail_with("Expected Future")
    }),
  ]
}

fn fixed_value_tests() -> List(UnitNode) {
  [
    it("nil is nil", fn() {
      // Act
      let found = is_nil(nil)

      // Assert
      found
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected True")
    }),
    it("max is not nil", fn() {
      // Act
      let found = is_nil(max)

      // Assert
      found
      |> should
      |> be_equal(False)
      |> or_fail_with("Expected False")
    }),
    it("max is max", fn() {
      // Act
      let found = is_max(max)

      // Assert
      found
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected True")
    }),
    it("nil is not max", fn() {
      // Act
      let found = is_max(nil)

      // Assert
      found
      |> should
      |> be_equal(False)
      |> or_fail_with("Expected False")
    }),
    it("a random UUID is neither nil nor max", fn() {
      // Arrange
      let uuid = v4()

      // Act
      let found = #(is_nil(uuid), is_max(uuid))

      // Assert
      found
      |> should
      |> be_equal(#(False, False))
      |> or_fail_with("Expected #(False, False)")
    }),
  ]
}

fn order_tests() -> List(UnitNode) {
  [
    it("nil sorts before max", fn() {
      // Act
      let found = dream_uuid.compare(nil, max)

      // Assert
      found |> should |> be_equal(Lt) |> or_fail_with("Expected Lt")
    }),
    it("max sorts after nil", fn() {
      // Act
      let found = dream_uuid.compare(max, nil)

      // Assert
      found |> should |> be_equal(Gt) |> or_fail_with("Expected Gt")
    }),
    it("a UUID is equal to itself", fn() {
      // Arrange
      let uuid = v4()

      // Act
      let found = dream_uuid.compare(uuid, uuid)

      // Assert
      found |> should |> be_equal(Eq) |> or_fail_with("Expected Eq")
    }),
    it("the last byte decides when the others are the same", fn() {
      // Arrange
      let a = unwrap(from_bit_array(<<0xff:120, 1:8>>), max)
      let b = unwrap(from_bit_array(<<0xff:120, 2:8>>), nil)

      // Act
      let found = dream_uuid.compare(a, b)

      // Assert
      found |> should |> be_equal(Lt) |> or_fail_with("Expected Lt")
    }),
    it("random pairs sort as their bytes do", fn() {
      // Arrange
      let pairs = random_pairs("compare")

      // Act
      let wrong =
        count(pairs, fn(pair) {
          let #(a, b) = pair
          dream_uuid.compare(uuid(a), uuid(b)) != bit_array.compare(a, b)
        })

      // Assert
      wrong |> should |> be_equal(0) |> or_fail_with("Expected 0 wrong orders")
    }),
    it("equal agrees with compare for random pairs and for each value", fn() {
      // Arrange
      let pairs = random_pairs("equal")
      let pairs = append(pairs, list.map(pairs, fn(pair) { #(pair.0, pair.0) }))

      // Act
      let wrong =
        count(pairs, fn(pair) {
          let #(a, b) = pair
          equal(uuid(a), uuid(b))
          != { dream_uuid.compare(uuid(a), uuid(b)) == Eq }
        })

      // Assert
      wrong |> should |> be_equal(0) |> or_fail_with("Expected 0 wrong answers")
    }),
  ]
}

fn round_trip_tests() -> List(UnitNode) {
  [
    it("10,000 random values come back from their bytes", fn() {
      // Arrange
      let blocks = seeded_blocks("bytes", 10_000)

      // Act
      let wrong =
        count(blocks, fn(bytes) {
          result.map(from_bit_array(bytes), to_bit_array) != Ok(bytes)
        })

      // Assert
      wrong
      |> should
      |> be_equal(0)
      |> or_fail_with("Expected 0 values that change")
    }),
  ]
}

/// A UUID from 16 bytes. The tests give 16 bytes only.
fn uuid(bytes: BitArray) -> Uuid {
  unwrap(from_bit_array(bytes), nil)
}

fn random_pairs(name: String) -> List(#(BitArray, BitArray)) {
  let blocks = seeded_blocks(name, 2000)
  zip(take(blocks, 1000), drop(blocks, 1000))
}

/// Random values from a new seed. The seed is printed, so a failed run can
/// be made again with `random_blocks(seed, count)`.
fn seeded_blocks(name: String, count: Int) -> List(BitArray) {
  let seed = new_seed()
  println("seed for " <> name <> ": " <> to_string(seed))
  random_blocks(seed, count)
}
