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

import dream_uuid/internal/md5.{md5}
import dream_uuid/internal/sha1.{sha1}
import gleam/bit_array.{bit_size}
import gleam/int.{bitwise_and, bitwise_or, to_base16}
import gleam/option.{type Option, None, Some}
import gleam/order.{type Order, break_tie}
import gleam/result.{map}
import gleam/string.{
  drop_start, length, lowercase, pad_start, slice, to_graphemes,
}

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

/// Why text is not a UUID.
pub type ParseError {
  /// The text does not have the necessary count of characters: 36 for
  /// `from_string`, 45 for `from_urn`. `length` is the count that the text
  /// has.
  WrongLength(length: Int)
  /// The character at `position` (from 0, in the text that the caller
  /// gave) is not permitted there.
  InvalidCharacter(position: Int, character: String)
  /// `from_urn` got text that does not start with `urn:uuid:`, in any case.
  MissingUrnPrefix
}

/// A bit array has the wrong size. `bits` is the size that the caller gave.
/// For a name that is not whole bytes, `expected_bits` is the next count
/// of whole bytes, in bits.
pub type SizeError {
  SizeError(expected_bits: Int, bits: Int)
}

/// A field of a builder is not correct.
pub type FieldError {
  /// An integer field is out of its range. `value` is the value that the
  /// caller gave.
  FieldOutOfRange(field: Field, value: Int)
  /// A bit array field does not have its size. `bits` is the size that the
  /// caller gave.
  FieldWrongSize(field: Field, expected_bits: Int, bits: Int)
}

/// The fields that a builder can refuse.
pub type Field {
  /// The 60-bit count of 100 ns steps from 1582-10-15, of v1 and v6.
  GregorianTimestamp
  /// The 48-bit Unix time in milliseconds of v7.
  UnixMilliseconds
  /// The 14-bit clock sequence of v1 and v6.
  ClockSequence
  /// The 48-bit node of v1 and v6.
  Node
  /// The 12 bits after the version of v7.
  RandA
  /// The 62 bits after the variant of v7.
  RandB
}

const word = 0x100000000

/// 2^48: the limit of a node and of the Unix milliseconds of v7.
const two_48 = 0x1000000000000

/// The count of 100 ns steps from 1582-10-15 to 1970-01-01, as its high 28
/// bits and its low 32 bits.
const gregorian_offset_high = 0x01b21dd2

const gregorian_offset_low = 0x13814000

/// The nil UUID: 128 zero bits (RFC 9562 section 5.9).
pub const nil = Uuid(0, 0, 0, 0)

/// The max UUID: 128 one bits (RFC 9562 section 5.10).
pub const max = Uuid(0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff)

/// The DNS namespace: 6ba7b810-9dad-11d1-80b4-00c04fd430c8.
pub const namespace_dns = Uuid(0x6ba7b810, 0x9dad11d1, 0x80b400c0, 0x4fd430c8)

/// The URL namespace: 6ba7b811-9dad-11d1-80b4-00c04fd430c8.
pub const namespace_url = Uuid(0x6ba7b811, 0x9dad11d1, 0x80b400c0, 0x4fd430c8)

/// The OID namespace: 6ba7b812-9dad-11d1-80b4-00c04fd430c8.
pub const namespace_oid = Uuid(0x6ba7b812, 0x9dad11d1, 0x80b400c0, 0x4fd430c8)

/// The X.500 namespace: 6ba7b814-9dad-11d1-80b4-00c04fd430c8.
pub const namespace_x500 = Uuid(0x6ba7b814, 0x9dad11d1, 0x80b400c0, 0x4fd430c8)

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

// Text ----------------------------------------------------------------------

/// Read the canonical text form: 8-4-4-4-12 hexadecimal digits, in
/// uppercase, lowercase or mixed case. Each other form is refused, also
/// braces, the URN form and 32 digits with no hyphens.
pub fn from_string(text: String) -> Result(Uuid, ParseError) {
  case length(text) {
    36 -> parse(to_graphemes(text), 0, 0, nil)
    count -> Error(WrongLength(count))
  }
}

/// The canonical text form, in lowercase:
/// `f81d4fae-7dec-11d0-a765-00a0c91e6bf6`.
pub fn to_string(uuid: Uuid) -> String {
  let Uuid(a, b, c, d) = uuid
  hex(a, 8)
  <> "-"
  <> hex(b / 0x10000, 4)
  <> "-"
  <> hex(b % 0x10000, 4)
  <> "-"
  <> hex(c / 0x10000, 4)
  <> "-"
  <> hex(c % 0x10000, 4)
  <> hex(d, 8)
}

/// Read the URN form of RFC 9562 section 4: `urn:uuid:`, then the
/// canonical form. The prefix is not case-sensitive (RFC 8141). A position
/// in an error counts from the start of the URN.
pub fn from_urn(text: String) -> Result(Uuid, ParseError) {
  case lowercase(slice(text, 0, 9)) {
    "urn:uuid:" ->
      case length(text) {
        45 -> parse(to_graphemes(drop_start(text, 9)), 0, 9, nil)
        count -> Error(WrongLength(count))
      }
    _ -> Error(MissingUrnPrefix)
  }
}

/// The URN form, in lowercase:
/// `urn:uuid:f81d4fae-7dec-11d0-a765-00a0c91e6bf6`.
pub fn to_urn(uuid: Uuid) -> String {
  "urn:uuid:" <> to_string(uuid)
}

fn hex(value: Int, digits: Int) -> String {
  value |> to_base16 |> lowercase |> pad_start(digits, "0")
}

fn parse(
  characters: List(String),
  position: Int,
  offset: Int,
  uuid: Uuid,
) -> Result(Uuid, ParseError) {
  case characters {
    [] -> Ok(uuid)
    [character, ..rest] ->
      case position == 8 || position == 13 || position == 18 || position == 23 {
        True ->
          case character {
            "-" -> parse(rest, position + 1, offset, uuid)
            _ -> Error(InvalidCharacter(position + offset, character))
          }
        False ->
          case hex_digit(character) {
            Ok(digit) ->
              parse(
                rest,
                position + 1,
                offset,
                add_digit(uuid, position, digit),
              )
            Error(Nil) -> Error(InvalidCharacter(position + offset, character))
          }
      }
  }
}

/// Add a digit to the word that holds the text position.
fn add_digit(uuid: Uuid, position: Int, digit: Int) -> Uuid {
  let Uuid(a, b, c, d) = uuid
  case position {
    _ if position < 8 -> Uuid(a * 16 + digit, b, c, d)
    _ if position < 18 -> Uuid(a, b * 16 + digit, c, d)
    _ if position < 28 -> Uuid(a, b, c * 16 + digit, d)
    _ -> Uuid(a, b, c, d * 16 + digit)
  }
}

fn hex_digit(character: String) -> Result(Int, Nil) {
  case character {
    "0" -> Ok(0)
    "1" -> Ok(1)
    "2" -> Ok(2)
    "3" -> Ok(3)
    "4" -> Ok(4)
    "5" -> Ok(5)
    "6" -> Ok(6)
    "7" -> Ok(7)
    "8" -> Ok(8)
    "9" -> Ok(9)
    "a" | "A" -> Ok(10)
    "b" | "B" -> Ok(11)
    "c" | "C" -> Ok(12)
    "d" | "D" -> Ok(13)
    "e" | "E" -> Ok(14)
    "f" | "F" -> Ok(15)
    _ -> Error(Nil)
  }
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

// Time fields ---------------------------------------------------------------

/// The time field of a UUID, in the unit of its version.
type Time {
  /// 100 ns steps from 1582-10-15, as the high 28 and the low 32 bits.
  Gregorian(high: Int, low: Int)
  /// Milliseconds from 1970-01-01.
  Unix(milliseconds: Int)
}

fn time(uuid: Uuid) -> Option(Time) {
  let Uuid(a, b, _, _) = uuid
  case variant(uuid) {
    Rfc ->
      case version(uuid) {
        V1 -> Some(Gregorian(b % 0x1000 * 0x10000 + b / 0x10000, a))
        V6 ->
          Some(Gregorian(
            a / 16,
            a % 16 * 0x10000000 + b / 0x10000 * 0x1000 + b % 0x1000,
          ))
        V7 -> Some(Unix(a * 0x10000 + b / 0x10000))
        V2 | V3 | V4 | V5 | V8 | Unknown(_) -> None
      }
    Ncs | Microsoft | Future -> None
  }
}

/// The time in a v1, v6 or v7 UUID of the RFC variant, in milliseconds
/// from the Unix epoch, rounded down. A v1 or v6 time before 1970 gives a
/// negative number. `None` for each other UUID.
pub fn unix_milliseconds(uuid: Uuid) -> Option(Int) {
  case time(uuid) {
    Some(Gregorian(high, low)) -> Some(gregorian_milliseconds(high, low).0)
    Some(Unix(milliseconds)) -> Some(milliseconds)
    None -> None
  }
}

/// The time in a v1, v6 or v7 UUID of the RFC variant, as whole seconds
/// from the Unix epoch and the nanoseconds after them (0 to 999,999,999).
/// v1 and v6 have steps of 100 ns, and v7 has steps of 1 ms. The pair is
/// the input of `timestamp.from_unix_seconds_and_nanoseconds` of
/// `gleam_time`. `None` for each other UUID.
pub fn unix_seconds_and_nanoseconds(uuid: Uuid) -> Option(#(Int, Int)) {
  case time(uuid) {
    Some(Gregorian(high, low)) -> {
      let #(milliseconds, steps) = gregorian_milliseconds(high, low)
      let seconds = floor_divide(milliseconds, 1000)
      Some(#(
        seconds,
        { { milliseconds - seconds * 1000 } * 10_000 + steps } * 100,
      ))
    }
    Some(Unix(milliseconds)) ->
      Some(#(milliseconds / 1000, milliseconds % 1000 * 1_000_000))
    None -> None
  }
}

/// Milliseconds from the Unix epoch, rounded down, and the 100 ns steps
/// after them (0 to 9,999), for a Gregorian time. Each value in the
/// arithmetic stays below 2^53.
fn gregorian_milliseconds(high: Int, low: Int) -> #(Int, Int) {
  let #(high, low) = case low < gregorian_offset_low {
    True -> #(
      high - gregorian_offset_high - 1,
      low - gregorian_offset_low + word,
    )
    False -> #(high - gregorian_offset_high, low - gregorian_offset_low)
  }
  let quotient = floor_divide(high, 10_000)
  let rest = { high - quotient * 10_000 } * word + low
  #(quotient * word + rest / 10_000, rest % 10_000)
}

/// Division that rounds down, for a positive divisor.
fn floor_divide(value: Int, divisor: Int) -> Int {
  case value < 0 {
    True -> { value + 1 } / divisor - 1
    False -> value / divisor
  }
}

/// The 14-bit clock sequence of a v1 or v6 UUID of the RFC variant.
/// `None` for each other UUID.
pub fn clock_sequence(uuid: Uuid) -> Option(Int) {
  let Uuid(_, _, c, _) = uuid
  case time(uuid) {
    Some(Gregorian(..)) -> Some(c / 0x10000 % 0x4000)
    Some(Unix(..)) | None -> None
  }
}

/// The 48-bit node of a v1 or v6 UUID of the RFC variant. `None` for each
/// other UUID.
pub fn node(uuid: Uuid) -> Option(Int) {
  let Uuid(_, _, c, d) = uuid
  case time(uuid) {
    Some(Gregorian(..)) -> Some(c % 0x10000 * word + d)
    Some(Unix(..)) | None -> None
  }
}

// Generators ----------------------------------------------------------------

/// A new v1 UUID: the Gregorian time, a clock sequence and a node.
///
/// The clock sequence and the node are random. They are made one time when
/// the module loads, and the node has the multicast bit set (RFC 9562
/// section 6.10). The package never reads a MAC address. The time comes
/// from the counter that `v6` also uses, so each `v1` and `v6` on one BEAM
/// node, or in one JavaScript realm, has a later time than the one before.
pub fn v1() -> Uuid {
  let #(high, low) = gregorian_clock()
  v1_at_clock(high, low)
}

/// A v1 UUID from its three fields. `timestamp` is the count of 100 ns
/// steps from 1582-10-15, as 60 bits, for example
/// `<<0x1EC9414:28, 0xC232AB00:32>>`. A value above 2^53 is not exact in a
/// JavaScript number, so write it as parts of 32 bits or less.
/// `clock_sequence` has 14 bits, and `node` has 48 bits.
pub fn v1_from(
  timestamp timestamp: BitArray,
  clock_sequence clock_sequence: Int,
  node node: Int,
) -> Result(Uuid, FieldError) {
  gregorian_fields(timestamp, clock_sequence, node, v1_layout)
}

/// A v3 UUID: the MD5 hash of the namespace and the UTF-8 bytes of the
/// name.
pub fn v3(namespace: Uuid, name: String) -> Uuid {
  name_based(namespace, <<name:utf8>>, 3, md5_words)
}

/// A v3 UUID of a name that is bytes. A name that is not whole bytes gives
/// a `SizeError`.
pub fn v3_bytes(namespace: Uuid, name: BitArray) -> Result(Uuid, SizeError) {
  whole_bytes(name)
  |> map(fn(name) { name_based(namespace, name, 3, md5_words) })
}

/// A new v4 UUID: 122 random bits from a cryptographically strong source.
pub fn v4() -> Uuid {
  let #(a, b, c, d) = random_words()
  set_version(Uuid(a, b, c, d), 4)
}

/// A v4 UUID from 16 bytes of the caller. The version and variant bits are
/// set, and the other 122 bits stay.
pub fn v4_from(bytes: BitArray) -> Result(Uuid, SizeError) {
  from_bit_array(bytes) |> map(set_version(_, 4))
}

/// A v5 UUID: the SHA-1 hash of the namespace and the UTF-8 bytes of the
/// name.
pub fn v5(namespace: Uuid, name: String) -> Uuid {
  name_based(namespace, <<name:utf8>>, 5, sha1_words)
}

/// A v5 UUID of a name that is bytes. A name that is not whole bytes gives
/// a `SizeError`.
pub fn v5_bytes(namespace: Uuid, name: BitArray) -> Result(Uuid, SizeError) {
  whole_bytes(name)
  |> map(fn(name) { name_based(namespace, name, 5, sha1_words) })
}

/// A new v6 UUID: the fields of v1 in an order that sorts by time.
///
/// Each v6 UUID gets a new random clock sequence and a new random node
/// with the multicast bit set (RFC 9562 section 5.6). The order comes from
/// the time: each `v1` and `v6` on one BEAM node, or in one JavaScript
/// realm, has a later time than the one before.
pub fn v6() -> Uuid {
  let #(high, low) = gregorian_clock()
  v6_at_clock(high, low)
}

/// A v6 UUID from its three fields. The arguments are those of `v1_from`.
pub fn v6_from(
  timestamp timestamp: BitArray,
  clock_sequence clock_sequence: Int,
  node node: Int,
) -> Result(Uuid, FieldError) {
  gregorian_fields(timestamp, clock_sequence, node, v6_layout)
}

/// A new v7 UUID. Each call on one BEAM node, or in one JavaScript realm,
/// returns a UUID that sorts after each UUID that an earlier call returned
/// there.
///
/// The layout is method 3 of RFC 9562 section 6.2: 48 bits of Unix
/// milliseconds, a 12-bit fraction of the millisecond, and 62 random bits.
/// A counter keeps the 60 time bits ahead of the last UUID. Above 4,096
/// UUIDs in one millisecond, or after the clock goes back, the time bits go
/// ahead of the clock by one step (1/4096 ms) for each UUID.
pub fn v7() -> Uuid {
  let #(milliseconds, fraction) = unix_clock()
  v7_at_clock(milliseconds, fraction)
}

/// A v7 UUID for a given time, with 74 random bits. Use it to make IDs for
/// old records. It gives no order between two calls with the same time.
/// The time must be from 0 to 2^48 - 1.
pub fn v7_at(unix_milliseconds: Int) -> Result(Uuid, FieldError) {
  case in_range(unix_milliseconds, two_48) {
    True -> {
      let #(_, b, c, d) = random_words()
      Ok(unix_layout(unix_milliseconds, b % 0x1000, c % 0x40000000, d))
    }
    False -> Error(FieldOutOfRange(UnixMilliseconds, unix_milliseconds))
  }
}

/// A v7 UUID from its three fields. `unix_milliseconds` has 48 bits and
/// `rand_a` has 12 bits. `rand_b` is 62 bits, for example
/// `<<0x18C4DC0C:30, 0x0C07398F:32>>`.
pub fn v7_from(
  unix_milliseconds unix_milliseconds: Int,
  rand_a rand_a: Int,
  rand_b rand_b: BitArray,
) -> Result(Uuid, FieldError) {
  case rand_b {
    <<high:30, low:32>> ->
      case in_range(unix_milliseconds, two_48), in_range(rand_a, 0x1000) {
        True, True -> Ok(unix_layout(unix_milliseconds, rand_a, high, low))
        False, True | False, False ->
          Error(FieldOutOfRange(UnixMilliseconds, unix_milliseconds))
        True, False -> Error(FieldOutOfRange(RandA, rand_a))
      }
    _ -> Error(FieldWrongSize(RandB, 62, bit_size(rand_b)))
  }
}

/// A v8 UUID from 16 bytes of the caller. The version and variant bits are
/// set, and the other 122 bits (custom_a, custom_b and custom_c) stay.
pub fn v8(bytes: BitArray) -> Result(Uuid, SizeError) {
  from_bit_array(bytes) |> map(set_version(_, 8))
}

/// A v7 UUID for a clock value: milliseconds and a 12-bit fraction. The
/// counter makes sure that the UUID sorts after the last one. `v7` gives
/// it the wall clock. The tests give it a clock that goes back.
@internal
pub fn v7_at_clock(milliseconds: Int, fraction: Int) -> Uuid {
  let #(milliseconds, fraction) = next_unix(milliseconds, fraction)
  let #(_, _, c, d) = random_words()
  unix_layout(milliseconds % two_48, fraction, c % 0x40000000, d)
}

/// A v1 UUID for a clock value: 100 ns steps from 1582-10-15, as the high
/// 28 and the low 32 bits.
@internal
pub fn v1_at_clock(high: Int, low: Int) -> Uuid {
  let #(high, low) = next_gregorian(high, low)
  let #(clock_sequence, node) = v1_fields()
  v1_layout(high % 0x10000000, low, clock_sequence, node)
}

/// A v6 UUID for a clock value, with a new random clock sequence and node.
@internal
pub fn v6_at_clock(high: Int, low: Int) -> Uuid {
  let #(high, low) = next_gregorian(high, low)
  let #(_, _, c, d) = random_words()
  // The multicast bit is the lowest bit of the first byte of the node.
  let node = { c % 0x10000 } |> bitwise_or(0x100)
  v6_layout(high % 0x10000000, low, c / 0x10000 % 0x4000, node * word + d)
}

fn gregorian_fields(
  timestamp: BitArray,
  clock_sequence: Int,
  node: Int,
  layout: fn(Int, Int, Int, Int) -> Uuid,
) -> Result(Uuid, FieldError) {
  case timestamp {
    <<high:28, low:32>> ->
      case in_range(clock_sequence, 0x4000), in_range(node, two_48) {
        True, True -> Ok(layout(high, low, clock_sequence, node))
        False, True | False, False ->
          Error(FieldOutOfRange(ClockSequence, clock_sequence))
        True, False -> Error(FieldOutOfRange(Node, node))
      }
    _ -> Error(FieldWrongSize(GregorianTimestamp, 60, bit_size(timestamp)))
  }
}

fn v1_layout(high: Int, low: Int, clock_sequence: Int, node: Int) -> Uuid {
  Uuid(
    low,
    high % 0x10000 * 0x10000 + 0x1000 + high / 0x10000,
    gregorian_tail(clock_sequence, node),
    node % word,
  )
}

fn v6_layout(high: Int, low: Int, clock_sequence: Int, node: Int) -> Uuid {
  Uuid(
    high * 16 + low / 0x10000000,
    low / 0x1000 % 0x10000 * 0x10000 + 0x6000 + low % 0x1000,
    gregorian_tail(clock_sequence, node),
    node % word,
  )
}

/// The variant, the clock sequence and the high 16 bits of the node.
fn gregorian_tail(clock_sequence: Int, node: Int) -> Int {
  0x80000000 + clock_sequence * 0x10000 + node / word
}

fn unix_layout(milliseconds: Int, rand_a: Int, high: Int, low: Int) -> Uuid {
  Uuid(
    milliseconds / 0x10000,
    milliseconds % 0x10000 * 0x10000 + 0x7000 + rand_a,
    0x80000000 + high,
    low,
  )
}

/// Set the version nibble and the variant bits of the RFC.
fn set_version(uuid: Uuid, version: Int) -> Uuid {
  let Uuid(a, b, c, d) = uuid
  Uuid(
    a,
    bitwise_and(b, 0xffff0fff) + version * 0x1000,
    bitwise_and(c, 0x3fffffff) + 0x80000000,
    d,
  )
}

fn name_based(
  namespace: Uuid,
  name: BitArray,
  version: Int,
  hash: fn(BitArray) -> #(Int, Int, Int, Int),
) -> Uuid {
  let #(a, b, c, d) = hash(<<to_bit_array(namespace):bits, name:bits>>)
  set_version(Uuid(a, b, c, d), version)
}

fn whole_bytes(name: BitArray) -> Result(BitArray, SizeError) {
  let bits = bit_size(name)
  case bits % 8 {
    0 -> Ok(name)
    rest -> Error(SizeError(expected_bits: bits - rest + 8, bits: bits))
  }
}

fn in_range(value: Int, limit: Int) -> Bool {
  value >= 0 && value < limit
}

fn md5_words(data: BitArray) -> #(Int, Int, Int, Int) {
  hash_md5(data)
}

fn sha1_words(data: BitArray) -> #(Int, Int, Int, Int) {
  let #(a, b, c, d, _) = hash_sha1(data)
  #(a, b, c, d)
}

// Externals -----------------------------------------------------------------

@external(erlang, "dream_uuid_ffi", "md5")
fn hash_md5(data: BitArray) -> #(Int, Int, Int, Int) {
  md5(data)
}

@external(erlang, "dream_uuid_ffi", "sha1")
fn hash_sha1(data: BitArray) -> #(Int, Int, Int, Int, Int) {
  sha1(data)
}

@external(erlang, "dream_uuid_ffi", "random_words")
@external(javascript, "./dream_uuid_ffi.mjs", "random_words")
fn random_words() -> #(Int, Int, Int, Int)

@external(erlang, "dream_uuid_ffi", "unix_clock")
@external(javascript, "./dream_uuid_ffi.mjs", "unix_clock")
fn unix_clock() -> #(Int, Int)

@external(erlang, "dream_uuid_ffi", "gregorian_clock")
@external(javascript, "./dream_uuid_ffi.mjs", "gregorian_clock")
fn gregorian_clock() -> #(Int, Int)

@external(erlang, "dream_uuid_ffi", "next_unix")
@external(javascript, "./dream_uuid_ffi.mjs", "next_unix")
fn next_unix(milliseconds: Int, fraction: Int) -> #(Int, Int)

@external(erlang, "dream_uuid_ffi", "next_gregorian")
@external(javascript, "./dream_uuid_ffi.mjs", "next_gregorian")
fn next_gregorian(high: Int, low: Int) -> #(Int, Int)

@external(erlang, "dream_uuid_ffi", "v1_fields")
@external(javascript, "./dream_uuid_ffi.mjs", "v1_fields")
fn v1_fields() -> #(Int, Int)
