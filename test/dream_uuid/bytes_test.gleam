//// The type and its bytes: the sizes, each version nibble, each variant,
//// the fixed values, the order and random round trips.

import dream_test/matchers.{
  be_equal, be_error, be_false, be_ok, be_true, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  Future, Microsoft, Ncs, Rfc, SizeError, Unknown, V1, V2, V3, V4, V5, V6, V7,
  V8, from_bit_array, is_max, is_nil, max, nil, to_bit_array, v4, variant,
  version,
}
import fixtures/new_seed.{new_seed}
import fixtures/random_blocks.{random_blocks}
import gleam/int.{to_string}
import gleam/io.{println}
import gleam/list.{append, drop, take, zip}
import gleam/order.{Eq, Gt, Lt}
import gleam/result.{unwrap}
import matchers/agree_on_equality.{agree_on_equality}
import matchers/sort_as_bytes.{sort_as_bytes}
import matchers/survive_byte_round_trip.{survive_byte_round_trip}

pub fn tests() -> TestSuite {
  describe("the type and its bytes", [
    group("sizes a UUID accepts", size_tests()),
    group("reading the version of a UUID", nibble_tests()),
    group("reading the layout of a UUID", variant_tests()),
    group("the nil and max UUIDs", fixed_value_tests()),
    group("comparing UUIDs", order_tests()),
    group("random UUIDs made from their bytes", round_trip_tests()),
  ])
}

fn size_tests() -> List(UnitNode) {
  [
    it("refuses 0 bits, because a UUID is 128 bits", fn() {
      // Act
      let result = from_bit_array(<<>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(expected_bits: 128, bits: 0))
      |> or_fail_with("Expected SizeError(128, 0)")
    }),
    it("refuses 120 bits, because a UUID is 128 bits", fn() {
      // Act
      let result = from_bit_array(<<0:size(120)>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(expected_bits: 128, bits: 120))
      |> or_fail_with("Expected SizeError(128, 120)")
    }),
    it("refuses 136 bits, because a UUID is 128 bits", fn() {
      // Act
      let result = from_bit_array(<<0:size(136)>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(expected_bits: 128, bits: 136))
      |> or_fail_with("Expected SizeError(128, 136)")
    }),
    it("refuses 127 bits, because a UUID is 128 bits", fn() {
      // Act
      let result = from_bit_array(<<0:size(127)>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(expected_bits: 128, bits: 127))
      |> or_fail_with("Expected SizeError(128, 127)")
    }),
    it("refuses 129 bits, because a UUID is 128 bits", fn() {
      // Act
      let result = from_bit_array(<<0:size(129)>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(expected_bits: 128, bits: 129))
      |> or_fail_with("Expected SizeError(128, 129)")
    }),
  ]
}

fn nibble_tests() -> List(UnitNode) {
  [
    group("a UUID marked as version 0", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 0:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports an unknown version, 0", fn() {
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
    group("a UUID marked as version 1", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 1:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports version 1", fn() {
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
    group("a UUID marked as version 2", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 2:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports version 2", fn() {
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
    group("a UUID marked as version 3", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 3:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports version 3", fn() {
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
    group("a UUID marked as version 4", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 4:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports version 4", fn() {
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
    group("a UUID marked as version 5", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 5:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports version 5", fn() {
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
    group("a UUID marked as version 6", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 6:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports version 6", fn() {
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
    group("a UUID marked as version 7", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 7:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports version 7", fn() {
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
    group("a UUID marked as version 8", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 8:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports version 8", fn() {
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
    group("a UUID marked as version 9", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 9:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports an unknown version, 9", fn() {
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
    group("a UUID marked as version 10", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 10:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports an unknown version, 10", fn() {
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
    group("a UUID marked as version 11", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 11:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports an unknown version, 11", fn() {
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
    group("a UUID marked as version 12", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 12:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports an unknown version, 12", fn() {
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
    group("a UUID marked as version 13", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 13:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports an unknown version, 13", fn() {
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
    group("a UUID marked as version 14", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 14:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports an unknown version, 14", fn() {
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
    group("a UUID marked as version 15", [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, 15:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_ok()
        |> be_equal(bits)
        |> or_fail_with("Expected the same bits back")
      }),
      it("reports an unknown version, 15", fn() {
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
    group("the old NCS layout", [
      it("is read from the lowest marker", fn() {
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
      it("is read from the second marker", fn() {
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
      it("is read from the third marker", fn() {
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
      it("is read from the highest marker", fn() {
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
    ]),
    group("the standard layout", [
      it("is read from its lower marker", fn() {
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
      it("is read from its upper marker", fn() {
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
    ]),
    it("reports a UUID in Microsoft's old layout", fn() {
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
    it("reports a UUID in the reserved layout", fn() {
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
    it("recognises the nil UUID as nil", fn() {
      // Act
      let found = is_nil(nil)

      // Assert
      found
      |> should
      |> be_true()
      |> or_fail_with("Expected True")
    }),
    it("does not take the max UUID for the nil UUID", fn() {
      // Act
      let found = is_nil(max)

      // Assert
      found
      |> should
      |> be_false()
      |> or_fail_with("Expected False")
    }),
    it("recognises the max UUID as max", fn() {
      // Act
      let found = is_max(max)

      // Assert
      found
      |> should
      |> be_true()
      |> or_fail_with("Expected True")
    }),
    it("does not take the nil UUID for the max UUID", fn() {
      // Act
      let found = is_max(nil)

      // Assert
      found
      |> should
      |> be_false()
      |> or_fail_with("Expected False")
    }),
    it("does not take a random UUID for the nil or max UUID", fn() {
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
    it("sorts the nil UUID before the max UUID", fn() {
      // Act
      let found = dream_uuid.compare(nil, max)

      // Assert
      found |> should |> be_equal(Lt) |> or_fail_with("Expected Lt")
    }),
    it("sorts the max UUID after the nil UUID", fn() {
      // Act
      let found = dream_uuid.compare(max, nil)

      // Assert
      found |> should |> be_equal(Gt) |> or_fail_with("Expected Gt")
    }),
    it("treats a UUID as equal to itself", fn() {
      // Arrange
      let uuid = v4()

      // Act
      let found = dream_uuid.compare(uuid, uuid)

      // Assert
      found |> should |> be_equal(Eq) |> or_fail_with("Expected Eq")
    }),
    it("decides by the last byte when all the others are the same", fn() {
      // Arrange
      let a = unwrap(from_bit_array(<<0xff:120, 1:8>>), max)
      let b = unwrap(from_bit_array(<<0xff:120, 2:8>>), nil)

      // Act
      let found = dream_uuid.compare(a, b)

      // Assert
      found |> should |> be_equal(Lt) |> or_fail_with("Expected Lt")
    }),
    it("sorts UUIDs in the same order as their bytes", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for compare: " <> to_string(seed))
      let blocks = random_blocks(seed, 2000)
      let pairs = zip(take(blocks, 1000), drop(blocks, 1000))

      // Assert
      pairs
      |> should
      |> sort_as_bytes()
      |> or_fail_with("Expected each pair to sort as its bytes do")
    }),
    it(
      "says two UUIDs are equal exactly when comparing them says so, for random pairs and for a UUID with itself",
      fn() {
        // Arrange
        let seed = new_seed()
        println("seed for equal: " <> to_string(seed))
        let blocks = random_blocks(seed, 2000)
        let pairs =
          append(
            zip(take(blocks, 1000), drop(blocks, 1000)),
            zip(take(blocks, 1000), take(blocks, 1000)),
          )

        // Assert
        pairs
        |> should
        |> agree_on_equality()
        |> or_fail_with("Expected equal to agree with compare")
      },
    ),
  ]
}

fn round_trip_tests() -> List(UnitNode) {
  [
    it("gives back 10,000 random UUIDs from their bytes", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for bytes: " <> to_string(seed))
      let blocks = random_blocks(seed, 10_000)

      // Assert
      blocks
      |> should
      |> survive_byte_round_trip()
      |> or_fail_with("Expected each value back from its bytes")
    }),
  ]
}
