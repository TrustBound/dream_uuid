//// UUIDs for Gleam: all of RFC 9562, on Erlang and on JavaScript.
////
//// Each 128-bit value is a valid `Uuid`, so the nil UUID, the max UUID and
//// each version from 0 to 15 can go in and come out again. The module makes
//// v1, v3, v4, v5, v6, v7 and v8 UUIDs, reads and writes the canonical text
//// form and the URN form, and reads the fields of each version.
////
//// No value above 2^53 is ever a JavaScript number. Thus a field that has
//// more than 53 bits, for example the 60-bit timestamp of v1, goes in as a
//// bit array, and the time of a UUID comes out as seconds and nanoseconds.

import gleam/bit_array.{bit_size}
import gleam/int
import gleam/order.{type Order, break_tie}

/// A UUID: 128 bits. Each 128-bit value is a valid `Uuid`.
///
/// The value holds the 128 bits as four words of 32 bits, from the left.
/// Each word is below 2^32, so it is exact on Erlang and on JavaScript.
pub opaque type Uuid {
  Uuid(Int, Int, Int, Int)
}

/// The version field: bits 48 to 51. `Unknown` holds the nibble for 0 and
/// for 9 to 15. The nil UUID gives `Unknown(0)`, and the max UUID gives
/// `Unknown(15)`. `version` never gives `Unknown` for a nibble from 1 to 8.
pub type Version {
  /// Gregorian time, clock sequence and node.
  V1
  /// DCE Security. RFC 9562 does not define its layout.
  V2
  /// The MD5 hash of a namespace and a name.
  V3
  /// Random.
  V4
  /// The SHA-1 hash of a namespace and a name.
  V5
  /// The fields of v1 in an order that sorts by time.
  V6
  /// Unix time in milliseconds, then random bits.
  V7
  /// Custom: 122 bits that the application defines.
  V8
  /// A nibble that RFC 9562 does not give a version: 0 or 9 to 15.
  Unknown(nibble: Int)
}

/// The variant field (RFC 9562 section 4.1, table 1).
pub type Variant {
  /// `0xxx`: NCS backward compatibility. The nil UUID is in this range.
  Ncs
  /// `10xx`: the variant of RFC 9562.
  Rfc
  /// `110x`: Microsoft backward compatibility.
  Microsoft
  /// `111x`: reserved. The max UUID is in this range.
  Future
}

/// A bit array has the wrong size. `bits` is the size that the caller gave.
/// For a name that is not whole bytes, `expected_bits` is the next count
/// of whole bytes, in bits.
pub type SizeError {
  SizeError(expected_bits: Int, bits: Int)
}

/// The nil UUID: 128 zero bits (RFC 9562 section 5.9).
pub const nil = Uuid(0, 0, 0, 0)

/// The max UUID: 128 one bits (RFC 9562 section 5.10).
pub const max = Uuid(0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff)

// Bytes ---------------------------------------------------------------------

/// Make a `Uuid` from 16 bytes. Each 16-byte value is accepted. Each other
/// size gives a `SizeError`.
pub fn from_bit_array(bytes: BitArray) -> Result(Uuid, SizeError) {
  case bytes {
    <<a:32, b:32, c:32, d:32>> -> Ok(Uuid(a, b, c, d))
    _ -> Error(SizeError(expected_bits: 128, bits: bit_size(bytes)))
  }
}

/// The 16 bytes of a UUID, in network byte order.
pub fn to_bit_array(uuid: Uuid) -> BitArray {
  let Uuid(a, b, c, d) = uuid
  <<a:32, b:32, c:32, d:32>>
}

// Questions -----------------------------------------------------------------

/// True for the nil UUID only.
pub fn is_nil(uuid: Uuid) -> Bool {
  uuid == nil
}

/// True for the max UUID only.
pub fn is_max(uuid: Uuid) -> Bool {
  uuid == max
}

/// The version field, as it is stored, for each variant.
pub fn version(uuid: Uuid) -> Version {
  let Uuid(_, b, _, _) = uuid
  case b / 0x1000 % 16 {
    1 -> V1
    2 -> V2
    3 -> V3
    4 -> V4
    5 -> V5
    6 -> V6
    7 -> V7
    8 -> V8
    nibble -> Unknown(nibble)
  }
}

/// The variant field.
pub fn variant(uuid: Uuid) -> Variant {
  let Uuid(_, _, c, _) = uuid
  case c / 0x20000000 {
    0 | 1 | 2 | 3 -> Ncs
    4 | 5 -> Rfc
    6 -> Microsoft
    _ -> Future
  }
}

/// Order two UUIDs by their bytes, as unsigned values, from the left.
/// PostgreSQL orders a `uuid` column the same way.
pub fn compare(a: Uuid, b: Uuid) -> Order {
  let Uuid(a1, a2, a3, a4) = a
  let Uuid(b1, b2, b3, b4) = b
  int.compare(a1, b1)
  |> break_tie(int.compare(a2, b2))
  |> break_tie(int.compare(a3, b3))
  |> break_tie(int.compare(a4, b4))
}

/// True when the 128 bits are the same.
pub fn equal(a: Uuid, b: Uuid) -> Bool {
  a == b
}
