//// The type and its bytes: the sizes, each version nibble, each variant,
//// the fixed values, the order and random round trips.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  type Uuid, type Variant, type Version, Future, Microsoft, Ncs, Rfc, SizeError,
  Unknown, V1, V2, V3, V4, V5, V6, V7, V8, equal, from_bit_array, is_max, is_nil,
  max, nil, to_bit_array, v4, variant, version,
}
import dream_uuid/support.{new_seed, random_blocks}
import gleam/bit_array
import gleam/int.{to_base2, to_string}
import gleam/io.{println}
import gleam/list.{append, count, drop, index_map, take, zip}
import gleam/order.{Eq, Gt, Lt}
import gleam/result.{unwrap}
import gleam/string.{inspect}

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
  list.map(
    [
      #(<<>>, 0),
      #(<<0:size(120)>>, 120),
      #(<<0:size(136)>>, 136),
      #(<<0:size(127)>>, 127),
      #(<<0:size(129)>>, 129),
    ],
    fn(example) {
      let #(bits, size) = example
      it("refuses " <> to_string(size) <> " bits", fn() {
        // Act
        let result = from_bit_array(bits)

        // Assert
        result
        |> should
        |> be_equal(Error(SizeError(expected_bits: 128, bits: size)))
        |> or_fail_with("Expected SizeError(128, " <> to_string(size) <> ")")
      })
    },
  )
}

fn nibble_tests() -> List(UnitNode) {
  let versions: List(Version) = [
    Unknown(0),
    V1,
    V2,
    V3,
    V4,
    V5,
    V6,
    V7,
    V8,
    Unknown(9),
    Unknown(10),
    Unknown(11),
    Unknown(12),
    Unknown(13),
    Unknown(14),
    Unknown(15),
  ]
  index_map(versions, fn(expected, nibble) {
    group("the nibble " <> to_string(nibble), [
      it("is accepted", fn() {
        // Arrange
        let bits = <<0xff:48, nibble:4, 0xfff:12, 0:64>>

        // Act
        let back = from_bit_array(bits) |> result.map(to_bit_array)

        // Assert
        back
        |> should
        |> be_equal(Ok(bits))
        |> or_fail_with("Expected the same bits back")
      }),
      it("gives " <> inspect(expected), fn() {
        // Arrange
        let uuid = unwrap(from_bit_array(<<0xff:48, nibble:4, 0xfff:76>>), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(expected)
        |> or_fail_with("Expected " <> inspect(expected))
      }),
    ])
  })
}

fn variant_tests() -> List(UnitNode) {
  let variants: List(Variant) = [
    Ncs,
    Ncs,
    Ncs,
    Ncs,
    Rfc,
    Rfc,
    Microsoft,
    Future,
  ]
  index_map(variants, fn(expected, bits) {
    it("the bits " <> to_base2(bits) <> " give " <> inspect(expected), fn() {
      // Arrange
      let uuid = unwrap(from_bit_array(<<0:64, bits:3, 0:61>>), max)

      // Act
      let found = variant(uuid)

      // Assert
      found
      |> should
      |> be_equal(expected)
      |> or_fail_with("Expected " <> inspect(expected))
    })
  })
}

fn fixed_value_tests() -> List(UnitNode) {
  [
    #("nil is nil", is_nil(nil), True),
    #("max is not nil", is_nil(max), False),
    #("max is max", is_max(max), True),
    #("nil is not max", is_max(nil), False),
  ]
  |> list.map(fn(example) {
    let #(name, found, expected) = example
    it(name, fn() {
      // Assert
      found
      |> should
      |> be_equal(expected)
      |> or_fail_with("Expected " <> inspect(expected))
    })
  })
  |> append([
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
  ])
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
