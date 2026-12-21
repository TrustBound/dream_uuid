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

import dream_errors.{type Error, Invalid}
import dream_uuid/name/md5.{md5}
import dream_uuid/name/sha1.{sha1}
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
  /// `parse_string`, 45 for `parse_urn`. `length` is the count that the text
  /// has.
  WrongLength(length: Int)
  /// The character at `position` (from 0, in the text that the caller
  /// gave) is not permitted there.
  InvalidCharacter(position: Int, character: String)
  /// `parse_urn` got text that does not start with `urn:uuid:`, in any case.
  MissingUrnPrefix
}

/// A bit array has the wrong size. `bits` is the size that the caller gave.
/// For a name that is not whole bytes, `expected_bits` is the next count
/// of whole bytes, in bits.
pub type SizeError {
  /// The supplied bit count differs from the required size.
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

// Time fields ---------------------------------------------------------------

/// The time field of a UUID, in the unit of its version.
type Time {
  /// 100 ns steps from 1582-10-15, as the high 28 and the low 32 bits.
  Gregorian(high: Int, low: Int)
  /// Milliseconds from 1970-01-01.
  Unix(milliseconds: Int)
}

// Bytes ---------------------------------------------------------------------

/// Make a `Uuid` from 16 bytes. Each 16-byte value is accepted. Each other
/// size gives a `SizeError`.
///
/// ## Example
///
/// ### Check parse bytes <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_parse_bytes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{nil, parse_bytes}
///
/// pub fn check_parse_bytes() -> Bool {
///   parse_bytes(<<0:128>>) == Ok(nil)
/// }
/// ```
pub fn parse_bytes(bytes: BitArray) -> Result(Uuid, SizeError) {
  case bytes {
    <<a:32, b:32, c:32, d:32>> -> Ok(Uuid(a, b, c, d))
    _ -> Error(SizeError(expected_bits: 128, bits: bit_size(bytes)))
  }
}

/// The 16 bytes of a UUID, in network byte order.
///
/// ## Example
///
/// ### Check to bit array <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_to_bit_array.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{nil, to_bit_array}
///
/// pub fn check_to_bit_array() -> Bool {
///   to_bit_array(nil) == <<0:128>>
/// }
/// ```
pub fn to_bit_array(uuid: Uuid) -> BitArray {
  let Uuid(a, b, c, d) = uuid
  <<a:32, b:32, c:32, d:32>>
}

// Text ----------------------------------------------------------------------

/// Read the canonical text form: 8-4-4-4-12 hexadecimal digits, in
/// uppercase, lowercase or mixed case. Each other form is refused, also
/// braces, the URN form and 32 digits with no hyphens.
///
/// ## Example
///
/// ### Check parse string <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_parse_string.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{nil, parse_string}
///
/// pub fn check_parse_string() -> Bool {
///   parse_string("00000000-0000-0000-0000-000000000000") == Ok(nil)
/// }
/// ```
pub fn parse_string(text: String) -> Result(Uuid, ParseError) {
  case length(text) {
    36 -> parse(to_graphemes(text), 0, 0, nil)
    count -> Error(WrongLength(count))
  }
}

/// The canonical text form, in lowercase:
/// `f81d4fae-7dec-11d0-a765-00a0c91e6bf6`.
///
/// ## Example
///
/// ### Check to string <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_to_string.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{max, to_string}
///
/// pub fn check_to_string() -> Bool {
///   to_string(max) == "ffffffff-ffff-ffff-ffff-ffffffffffff"
/// }
/// ```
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
///
/// ## Example
///
/// ### Check parse urn <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_parse_urn.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{nil, parse_urn}
///
/// pub fn check_parse_urn() -> Bool {
///   parse_urn("urn:uuid:00000000-0000-0000-0000-000000000000") == Ok(nil)
/// }
/// ```
pub fn parse_urn(text: String) -> Result(Uuid, ParseError) {
  case lowercase(slice(text, 0, 9)) {
    "urn:uuid:" -> parse_urn_body(text)
    _ -> Error(MissingUrnPrefix)
  }
}

/// The URN form, in lowercase:
/// `urn:uuid:f81d4fae-7dec-11d0-a765-00a0c91e6bf6`.
///
/// ## Example
///
/// ### Check to urn string <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_to_urn_string.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{nil, to_urn_string}
///
/// pub fn check_to_urn_string() -> Bool {
///   to_urn_string(nil) == "urn:uuid:00000000-0000-0000-0000-000000000000"
/// }
/// ```
pub fn to_urn_string(uuid: Uuid) -> String {
  "urn:uuid:" <> to_string(uuid)
}

// Questions -----------------------------------------------------------------

/// True for the nil UUID only.
///
/// ## Example
///
/// ### Check is nil <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_is_nil.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{is_nil, nil}
///
/// pub fn check_is_nil() -> Bool {
///   is_nil(nil)
/// }
/// ```
pub fn is_nil(uuid: Uuid) -> Bool {
  uuid == nil
}

/// True for the max UUID only.
///
/// ## Example
///
/// ### Check is max <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_is_max.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{is_max, max}
///
/// pub fn check_is_max() -> Bool {
///   is_max(max)
/// }
/// ```
pub fn is_max(uuid: Uuid) -> Bool {
  uuid == max
}

/// The version field, as it is stored, for each variant.
///
/// ## Example
///
/// ### Check version <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_version.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V1, namespace_dns, version}
///
/// pub fn check_version() -> Bool {
///   version(namespace_dns) == V1
/// }
/// ```
pub fn version(uuid: Uuid) -> Version {
  let Uuid(_, b, _, _) = uuid
  get_version(b / 0x1000 % 16)
}

/// The variant field.
///
/// ## Example
///
/// ### Check variant <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_variant.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{Rfc, namespace_url, variant}
///
/// pub fn check_variant() -> Bool {
///   variant(namespace_url) == Rfc
/// }
/// ```
pub fn variant(uuid: Uuid) -> Variant {
  let Uuid(_, _, c, _) = uuid
  get_variant(c / 0x20000000)
}

/// Order two UUIDs by their bytes, as unsigned values, from the left.
/// PostgreSQL orders a `uuid` column the same way.
///
/// ## Example
///
/// ### Check compare <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_compare.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{compare, max, nil}
/// import gleam/order.{Lt}
///
/// pub fn check_compare() -> Bool {
///   compare(nil, max) == Lt
/// }
/// ```
pub fn compare(a: Uuid, b: Uuid) -> Order {
  let Uuid(a1, a2, a3, a4) = a
  let Uuid(b1, b2, b3, b4) = b
  int.compare(a1, b1)
  |> break_tie(int.compare(a2, b2))
  |> break_tie(int.compare(a3, b3))
  |> break_tie(int.compare(a4, b4))
}

/// True when the 128 bits are the same.
///
/// ## Example
///
/// ### Check equal <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_equal.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{equal, nil}
///
/// pub fn check_equal() -> Bool {
///   equal(nil, nil)
/// }
/// ```
pub fn equal(a: Uuid, b: Uuid) -> Bool {
  a == b
}

/// The time in a v1, v6 or v7 UUID of the RFC variant, in milliseconds
/// from the Unix epoch, rounded down. A v1 or v6 time before 1970 gives a
/// negative number. `None` for each other UUID.
///
/// ## Example
///
/// ### Check get unix milliseconds <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_get_unix_milliseconds.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{get_unix_milliseconds, nil}
/// import gleam/option.{None}
///
/// pub fn check_get_unix_milliseconds() -> Bool {
///   get_unix_milliseconds(nil) == None
/// }
/// ```
pub fn get_unix_milliseconds(uuid: Uuid) -> Option(Int) {
  case time(uuid) {
    Some(Gregorian(high, low)) -> Some(gregorian_to_milliseconds(high, low).0)
    Some(Unix(milliseconds)) -> Some(milliseconds)
    None -> None
  }
}

/// The time in a v1, v6 or v7 UUID of the RFC variant, as whole seconds
/// from the Unix epoch and the nanoseconds after them (0 to 999,999,999).
/// v1 and v6 have steps of 100 ns, and v7 has steps of 1 ms. The pair is
/// the input of `timestamp.from_unix_seconds_and_nanoseconds` of
/// `gleam_time`. `None` for each other UUID.
///
/// ## Example
///
/// ### Check get unix seconds and nanoseconds <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_get_unix_seconds_and_nanoseconds.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{get_unix_seconds_and_nanoseconds, max}
/// import gleam/option.{None}
///
/// pub fn check_get_unix_seconds_and_nanoseconds() -> Bool {
///   get_unix_seconds_and_nanoseconds(max) == None
/// }
/// ```
pub fn get_unix_seconds_and_nanoseconds(uuid: Uuid) -> Option(#(Int, Int)) {
  case time(uuid) {
    Some(Gregorian(high, low)) -> Some(gregorian_to_seconds(high, low))
    Some(Unix(milliseconds)) ->
      Some(#(milliseconds / 1000, milliseconds % 1000 * 1_000_000))
    None -> None
  }
}

/// The 14-bit clock sequence of a v1 or v6 UUID of the RFC variant.
/// `None` for each other UUID.
///
/// ## Example
///
/// ### Check get clock sequence <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_get_clock_sequence.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{get_clock_sequence, namespace_dns}
/// import gleam/option.{Some}
///
/// pub fn check_get_clock_sequence() -> Bool {
///   get_clock_sequence(namespace_dns) == Some(0x00b4)
/// }
/// ```
pub fn get_clock_sequence(uuid: Uuid) -> Option(Int) {
  let Uuid(_, _, c, _) = uuid
  case time(uuid) {
    Some(Gregorian(..)) -> Some(c / 0x10000 % 0x4000)
    Some(Unix(..)) | None -> None
  }
}

/// The 48-bit node of a v1 or v6 UUID of the RFC variant. `None` for each
/// other UUID.
///
/// ## Example
///
/// ### Check node <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_node.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{namespace_dns, node}
/// import gleam/option.{Some}
///
/// pub fn check_node() -> Bool {
///   node(namespace_dns) == Some(0x00c04fd430c8)
/// }
/// ```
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
///
/// ## Example
///
/// ### Check v1 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_v1.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V1, v1, version}
///
/// pub fn check_v1() -> Bool {
///   version(v1()) == V1
/// }
/// ```
pub fn v1() -> Uuid {
  let #(high, low) = gregorian_clock()
  create_v1_at_clock(high, low)
}

/// A v1 UUID from its three fields. `timestamp` is the count of 100 ns
/// steps from 1582-10-15, as 60 bits, for example
/// `<<0x1EC9414:28, 0xC232AB00:32>>`. A value above 2^53 is not exact in a
/// JavaScript number, so write it as parts of 32 bits or less.
/// `clock_sequence` has 14 bits, and `node` has 48 bits.
///
/// ## Example
///
/// ### Check build v1 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_build_v1.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{ClockSequence, FieldOutOfRange, build_v1}
///
/// pub fn check_build_v1() -> Bool {
///   build_v1(<<0:60>>, 16_384, 0) == Error(FieldOutOfRange(ClockSequence, 16_384))
/// }
/// ```
pub fn build_v1(
  timestamp timestamp: BitArray,
  clock_sequence clock_sequence: Int,
  node node: Int,
) -> Result(Uuid, FieldError) {
  validate_gregorian_fields(timestamp, clock_sequence, node, format_v1)
}

/// A v3 UUID: the MD5 hash of the namespace and the UTF-8 bytes of the
/// name.
///
/// ## Example
///
/// ### Check v3 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_v3.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V3, namespace_dns, v3, version}
///
/// pub fn check_v3() -> Bool {
///   version(v3(namespace_dns, "example.org")) == V3
/// }
/// ```
pub fn v3(namespace: Uuid, name: String) -> Uuid {
  create_from_name(namespace, <<name:utf8>>, 3, get_v3_words)
}

/// A v3 UUID of a name that is bytes. A name that is not whole bytes gives
/// a `SizeError`.
///
/// ## Example
///
/// ### Check create v3 from bytes <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_create_v3_from_bytes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{create_v3_from_bytes, namespace_dns, v3}
///
/// pub fn check_create_v3_from_bytes() -> Bool {
///   create_v3_from_bytes(namespace_dns, <<"example.org":utf8>>)
///   == Ok(v3(namespace_dns, "example.org"))
/// }
/// ```
pub fn create_v3_from_bytes(
  namespace: Uuid,
  name: BitArray,
) -> Result(Uuid, SizeError) {
  require_whole_bytes(name)
  |> map(fn(name) { create_from_name(namespace, name, 3, get_v3_words) })
}

/// A new v4 UUID: 122 random bits from a cryptographically strong source.
///
/// ## Example
///
/// ### Check v4 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_v4.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V4, v4, version}
///
/// pub fn check_v4() -> Bool {
///   version(v4()) == V4
/// }
/// ```
pub fn v4() -> Uuid {
  let #(a, b, c, d) = random_words()
  set_version(Uuid(a, b, c, d), 4)
}

/// A v4 UUID from 16 bytes of the caller. The version and variant bits are
/// set, and the other 122 bits stay.
///
/// ## Example
///
/// ### Check build v4 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_build_v4.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{SizeError, build_v4}
///
/// pub fn check_build_v4() -> Bool {
///   build_v4(<<0:32>>) == Error(SizeError(128, 32))
/// }
/// ```
pub fn build_v4(bytes: BitArray) -> Result(Uuid, SizeError) {
  parse_bytes(bytes) |> map(set_version(_, 4))
}

/// A v5 UUID: the SHA-1 hash of the namespace and the UTF-8 bytes of the
/// name.
///
/// ## Example
///
/// ### Check v5 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_v5.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V5, namespace_dns, v5, version}
///
/// pub fn check_v5() -> Bool {
///   version(v5(namespace_dns, "example.org")) == V5
/// }
/// ```
pub fn v5(namespace: Uuid, name: String) -> Uuid {
  create_from_name(namespace, <<name:utf8>>, 5, get_v5_words)
}

/// A v5 UUID of a name that is bytes. A name that is not whole bytes gives
/// a `SizeError`.
///
/// ## Example
///
/// ### Check create v5 from bytes <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_create_v5_from_bytes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{create_v5_from_bytes, namespace_dns, v5}
///
/// pub fn check_create_v5_from_bytes() -> Bool {
///   create_v5_from_bytes(namespace_dns, <<"example.org":utf8>>)
///   == Ok(v5(namespace_dns, "example.org"))
/// }
/// ```
pub fn create_v5_from_bytes(
  namespace: Uuid,
  name: BitArray,
) -> Result(Uuid, SizeError) {
  require_whole_bytes(name)
  |> map(fn(name) { create_from_name(namespace, name, 5, get_v5_words) })
}

/// A new v6 UUID: the fields of v1 in an order that sorts by time.
///
/// Each v6 UUID gets a new random clock sequence and a new random node
/// with the multicast bit set (RFC 9562 section 5.6). The order comes from
/// the time: each `v1` and `v6` on one BEAM node, or in one JavaScript
/// realm, has a later time than the one before.
///
/// ## Example
///
/// ### Check v6 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_v6.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V6, v6, version}
///
/// pub fn check_v6() -> Bool {
///   version(v6()) == V6
/// }
/// ```
pub fn v6() -> Uuid {
  let #(high, low) = gregorian_clock()
  create_v6_at_clock(high, low)
}

/// A v6 UUID from its three fields. The arguments are those of `build_v1`.
///
/// ## Example
///
/// ### Check build v6 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_build_v6.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{FieldOutOfRange, Node, build_v6}
///
/// pub fn check_build_v6() -> Bool {
///   build_v6(<<0:60>>, 0, -1) == Error(FieldOutOfRange(Node, -1))
/// }
/// ```
pub fn build_v6(
  timestamp timestamp: BitArray,
  clock_sequence clock_sequence: Int,
  node node: Int,
) -> Result(Uuid, FieldError) {
  validate_gregorian_fields(timestamp, clock_sequence, node, format_v6)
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
///
/// ## Example
///
/// ### Check v7 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_v7.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V7, v7, version}
///
/// pub fn check_v7() -> Bool {
///   version(v7()) == V7
/// }
/// ```
pub fn v7() -> Uuid {
  let #(milliseconds, fraction) = unix_clock()
  create_v7_at_clock(milliseconds, fraction)
}

/// A v7 UUID for a given time, with 74 random bits. Use it to make IDs for
/// old records. It gives no order between two calls with the same time.
/// The time must be from 0 to 2^48 - 1.
///
/// ## Example
///
/// ### Check create v7 at <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_create_v7_at.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{FieldOutOfRange, UnixMilliseconds, create_v7_at}
///
/// pub fn check_create_v7_at() -> Bool {
///   create_v7_at(-1) == Error(FieldOutOfRange(UnixMilliseconds, -1))
/// }
/// ```
pub fn create_v7_at(unix_milliseconds: Int) -> Result(Uuid, FieldError) {
  case is_in_range(unix_milliseconds, two_48) {
    True -> {
      let #(_, b, c, d) = random_words()
      Ok(format_v7(unix_milliseconds, b % 0x1000, c % 0x40000000, d))
    }
    False -> Error(FieldOutOfRange(UnixMilliseconds, unix_milliseconds))
  }
}

/// A v7 UUID from its three fields. `unix_milliseconds` has 48 bits and
/// `rand_a` has 12 bits. `rand_b` is 62 bits, for example
/// `<<0x18C4DC0C:30, 0x0C07398F:32>>`.
///
/// ## Example
///
/// ### Check build v7 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_build_v7.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{FieldOutOfRange, RandA, build_v7}
///
/// pub fn check_build_v7() -> Bool {
///   build_v7(0, 4096, <<0:62>>) == Error(FieldOutOfRange(RandA, 4096))
/// }
/// ```
pub fn build_v7(
  unix_milliseconds unix_milliseconds: Int,
  rand_a rand_a: Int,
  rand_b rand_b: BitArray,
) -> Result(Uuid, FieldError) {
  case rand_b {
    <<high:30, low:32>> ->
      validate_unix_fields(unix_milliseconds, rand_a, high, low)
    _ -> Error(FieldWrongSize(RandB, 62, bit_size(rand_b)))
  }
}

/// A v8 UUID from 16 bytes of the caller. The version and variant bits are
/// set, and the other 122 bits (custom_a, custom_b and custom_c) stay.
///
/// ## Example
///
/// ### Check v8 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_v8.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{SizeError, v8}
///
/// pub fn check_v8() -> Bool {
///   v8(<<1, 2>>) == Error(SizeError(128, 16))
/// }
/// ```
pub fn v8(bytes: BitArray) -> Result(Uuid, SizeError) {
  parse_bytes(bytes) |> map(set_version(_, 8))
}

/// A v7 UUID for a clock value: milliseconds and a 12-bit fraction. The
/// counter makes sure that the UUID sorts after the last one. `v7` gives
/// it the wall clock. Use an application clock when the host supplies time separately.
///
/// ## Example
///
/// ### Check create v7 at clock <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_create_v7_at_clock.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V7, create_v7_at_clock, version}
///
/// pub fn check_create_v7_at_clock() -> Bool {
///   version(create_v7_at_clock(0, 0)) == V7
/// }
/// ```
pub fn create_v7_at_clock(milliseconds: Int, fraction: Int) -> Uuid {
  let #(milliseconds, fraction) = get_next_unix_time(milliseconds, fraction)
  let #(_, _, c, d) = random_words()
  format_v7(milliseconds % two_48, fraction, c % 0x40000000, d)
}

/// A v1 UUID for a clock value: 100 ns steps from 1582-10-15, as the high
/// 28 and the low 32 bits.
///
/// ## Example
///
/// ### Check create v1 at clock <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_create_v1_at_clock.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V1, create_v1_at_clock, version}
///
/// pub fn check_create_v1_at_clock() -> Bool {
///   version(create_v1_at_clock(0, 0)) == V1
/// }
/// ```
pub fn create_v1_at_clock(high: Int, low: Int) -> Uuid {
  let #(high, low) = get_next_gregorian_time(high, low)
  let #(sequence, node) = v1_fields()
  format_v1(high % 0x10000000, low, sequence, node)
}

/// A v6 UUID for a clock value, with a new random clock sequence and node.
///
/// ## Example
///
/// ### Check create v6 at clock <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_create_v6_at_clock.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid.{V6, create_v6_at_clock, version}
///
/// pub fn check_create_v6_at_clock() -> Bool {
///   version(create_v6_at_clock(0, 0)) == V6
/// }
/// ```
pub fn create_v6_at_clock(high: Int, low: Int) -> Uuid {
  let #(high, low) = get_next_gregorian_time(high, low)
  let #(_, _, c, d) = random_words()
  // The multicast bit is the lowest bit of the first byte of the node.
  let node = { c % 0x10000 } |> bitwise_or(0x100)
  format_v6(high % 0x10000000, low, c / 0x10000 % 0x4000, node * word + d)
}

/// Convert an invalid UUID string or URN without losing its position.
///
/// ## Example
///
/// ### Check parse error to error <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_parse_error_to_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_errors.{Invalid}
/// import dream_uuid.{InvalidCharacter, parse_error_to_error}
///
/// pub fn check_parse_error_to_error() -> Bool {
///   parse_error_to_error(InvalidCharacter(5, "z"))
///   == Invalid("Invalid UUID text", InvalidCharacter(5, "z"))
/// }
/// ```
pub fn parse_error_to_error(cause: ParseError) -> Error(ParseError) {
  Invalid("Invalid UUID text", cause)
}

/// Preserve the expected and actual bit counts for an invalid byte array.
///
/// ## Example
///
/// ### Check size error to error <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_size_error_to_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_errors.{Invalid}
/// import dream_uuid.{SizeError, size_error_to_error}
///
/// pub fn check_size_error_to_error() -> Bool {
///   size_error_to_error(SizeError(128, 64))
///   == Invalid("Invalid UUID input size", SizeError(128, 64))
/// }
/// ```
pub fn size_error_to_error(cause: SizeError) -> Error(SizeError) {
  Invalid("Invalid UUID input size", cause)
}

/// Keep the field and the rejected value or size in a shared error.
///
/// ## Example
///
/// ### Check field error to error <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_field_error_to_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_errors.{Invalid}
/// import dream_uuid.{FieldOutOfRange, Node, field_error_to_error}
///
/// pub fn check_field_error_to_error() -> Bool {
///   field_error_to_error(FieldOutOfRange(Node, -1))
///   == Invalid("Invalid UUID field", FieldOutOfRange(Node, -1))
/// }
/// ```
pub fn field_error_to_error(cause: FieldError) -> Error(FieldError) {
  Invalid("Invalid UUID field", cause)
}

fn get_version(nibble: Int) -> Version {
  case nibble {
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

fn get_variant(prefix: Int) -> Variant {
  case prefix {
    0 | 1 | 2 | 3 -> Ncs
    4 | 5 -> Rfc
    6 -> Microsoft
    _ -> Future
  }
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
      parse_character(character, rest, position, offset, uuid)
  }
}

fn parse_character(
  character: String,
  rest: List(String),
  position: Int,
  offset: Int,
  uuid: Uuid,
) -> Result(Uuid, ParseError) {
  case position {
    8 | 13 | 18 | 23 -> parse_hyphen(character, rest, position, offset, uuid)
    _ -> parse_digit(character, rest, position, offset, uuid)
  }
}

fn parse_hyphen(
  character: String,
  rest: List(String),
  position: Int,
  offset: Int,
  uuid: Uuid,
) -> Result(Uuid, ParseError) {
  case character {
    "-" -> parse(rest, position + 1, offset, uuid)
    _ -> Error(InvalidCharacter(position + offset, character))
  }
}

fn parse_digit(
  character: String,
  rest: List(String),
  position: Int,
  offset: Int,
  uuid: Uuid,
) -> Result(Uuid, ParseError) {
  case parse_hex_digit(character) {
    Ok(digit) ->
      parse(rest, position + 1, offset, add_digit(uuid, position, digit))
    Error(Nil) -> Error(InvalidCharacter(position + offset, character))
  }
}

/// Add a digit to the word that holds the text position.
fn add_digit(uuid: Uuid, position: Int, digit: Int) -> Uuid {
  case uuid, position {
    Uuid(a, b, c, d), n if n < 8 -> Uuid(a * 16 + digit, b, c, d)
    Uuid(a, b, c, d), n if n < 18 -> Uuid(a, b * 16 + digit, c, d)
    Uuid(a, b, c, d), n if n < 28 -> Uuid(a, b, c * 16 + digit, d)
    Uuid(a, b, c, d), _ -> Uuid(a, b, c, d * 16 + digit)
  }
}

fn parse_hex_digit(character: String) -> Result(Int, Nil) {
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

fn time(uuid: Uuid) -> Option(Time) {
  case variant(uuid) {
    Rfc -> get_rfc_time(uuid, version(uuid))
    Ncs | Microsoft | Future -> None
  }
}

fn get_rfc_time(uuid: Uuid, version: Version) -> Option(Time) {
  case uuid, version {
    Uuid(a, b, _, _), V1 ->
      Some(Gregorian(b % 0x1000 * 0x10000 + b / 0x10000, a))
    Uuid(a, b, _, _), V6 ->
      Some(Gregorian(
        a / 16,
        a % 16 * 0x10000000 + b / 0x10000 * 0x1000 + b % 0x1000,
      ))
    Uuid(a, b, _, _), V7 -> Some(Unix(a * 0x10000 + b / 0x10000))
    _, _ -> None
  }
}

/// Milliseconds from the Unix epoch, rounded down, and the 100 ns steps
/// after them (0 to 9,999), for a Gregorian time. Each value in the
/// arithmetic stays below 2^53.
fn gregorian_to_milliseconds(high: Int, low: Int) -> #(Int, Int) {
  let #(high, low) = case low < gregorian_offset_low {
    True -> #(
      high - gregorian_offset_high - 1,
      low - gregorian_offset_low + word,
    )
    False -> #(high - gregorian_offset_high, low - gregorian_offset_low)
  }
  let quotient = get_floor_quotient(high, 10_000)
  let rest = { high - quotient * 10_000 } * word + low
  #(quotient * word + rest / 10_000, rest % 10_000)
}

/// Division that rounds down, for a positive divisor.
fn get_floor_quotient(value: Int, divisor: Int) -> Int {
  case value < 0 {
    True -> { value + 1 } / divisor - 1
    False -> value / divisor
  }
}

fn validate_gregorian_fields(
  timestamp: BitArray,
  clock_sequence: Int,
  node: Int,
  layout: fn(Int, Int, Int, Int) -> Uuid,
) -> Result(Uuid, FieldError) {
  case timestamp {
    <<high:28, low:32>> ->
      validate_clock_sequence(high, low, clock_sequence, node, layout)
    _ -> Error(FieldWrongSize(GregorianTimestamp, 60, bit_size(timestamp)))
  }
}

fn format_v1(high: Int, low: Int, clock_sequence: Int, node: Int) -> Uuid {
  Uuid(
    low,
    high % 0x10000 * 0x10000 + 0x1000 + high / 0x10000,
    build_gregorian_tail(clock_sequence, node),
    node % word,
  )
}

fn format_v6(high: Int, low: Int, clock_sequence: Int, node: Int) -> Uuid {
  Uuid(
    high * 16 + low / 0x10000000,
    low / 0x1000 % 0x10000 * 0x10000 + 0x6000 + low % 0x1000,
    build_gregorian_tail(clock_sequence, node),
    node % word,
  )
}

/// The variant, the clock sequence and the high 16 bits of the node.
fn build_gregorian_tail(clock_sequence: Int, node: Int) -> Int {
  0x80000000 + clock_sequence * 0x10000 + node / word
}

fn format_v7(milliseconds: Int, rand_a: Int, high: Int, low: Int) -> Uuid {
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

fn create_from_name(
  namespace: Uuid,
  name: BitArray,
  version: Int,
  hash: fn(BitArray) -> #(Int, Int, Int, Int),
) -> Uuid {
  let #(a, b, c, d) = hash(<<to_bit_array(namespace):bits, name:bits>>)
  set_version(Uuid(a, b, c, d), version)
}

fn require_whole_bytes(name: BitArray) -> Result(BitArray, SizeError) {
  let bits = bit_size(name)
  case bits % 8 {
    0 -> Ok(name)
    rest -> Error(SizeError(expected_bits: bits - rest + 8, bits: bits))
  }
}

fn is_in_range(value: Int, limit: Int) -> Bool {
  value >= 0 && value < limit
}

fn get_v3_words(data: BitArray) -> #(Int, Int, Int, Int) {
  get_md5_digest(data)
}

fn get_v5_words(data: BitArray) -> #(Int, Int, Int, Int) {
  let #(a, b, c, d, _) = get_sha1_digest(data)
  #(a, b, c, d)
}

// Externals -----------------------------------------------------------------

@external(erlang, "dream_uuid_ffi", "md5")
fn get_md5_digest(data: BitArray) -> #(Int, Int, Int, Int) {
  md5(data)
}

@external(erlang, "dream_uuid_ffi", "sha1")
fn get_sha1_digest(data: BitArray) -> #(Int, Int, Int, Int, Int) {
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
fn get_next_unix_time(milliseconds: Int, fraction: Int) -> #(Int, Int)

@external(erlang, "dream_uuid_ffi", "next_gregorian")
@external(javascript, "./dream_uuid_ffi.mjs", "next_gregorian")
fn get_next_gregorian_time(high: Int, low: Int) -> #(Int, Int)

@external(erlang, "dream_uuid_ffi", "v1_fields")
@external(javascript, "./dream_uuid_ffi.mjs", "v1_fields")
fn v1_fields() -> #(Int, Int)

fn parse_urn_body(text: String) -> Result(Uuid, ParseError) {
  case length(text) {
    45 -> parse(to_graphemes(drop_start(text, 9)), 0, 9, nil)
    count -> Error(WrongLength(count))
  }
}

fn gregorian_to_seconds(high: Int, low: Int) -> #(Int, Int) {
  let #(milliseconds, steps) = gregorian_to_milliseconds(high, low)
  let seconds = get_floor_quotient(milliseconds, 1000)
  #(seconds, { { milliseconds - seconds * 1000 } * 10_000 + steps } * 100)
}

fn validate_unix_fields(
  milliseconds: Int,
  rand_a: Int,
  high: Int,
  low: Int,
) -> Result(Uuid, FieldError) {
  case is_in_range(milliseconds, two_48), is_in_range(rand_a, 0x1000) {
    True, True -> Ok(format_v7(milliseconds, rand_a, high, low))
    False, _ -> Error(FieldOutOfRange(UnixMilliseconds, milliseconds))
    True, False -> Error(FieldOutOfRange(RandA, rand_a))
  }
}

fn validate_clock_sequence(
  high: Int,
  low: Int,
  sequence: Int,
  node: Int,
  layout: fn(Int, Int, Int, Int) -> Uuid,
) -> Result(Uuid, FieldError) {
  case is_in_range(sequence, 0x4000), is_in_range(node, two_48) {
    True, True -> Ok(layout(high, low, sequence, node))
    False, _ -> Error(FieldOutOfRange(ClockSequence, sequence))
    True, False -> Error(FieldOutOfRange(Node, node))
  }
}
