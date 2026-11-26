//// The text forms: the parse rules with their exact errors, the URN form,
//// and random round trips through text.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  type ParseError, type Uuid, InvalidCharacter, MissingUrnPrefix, WrongLength,
  from_bit_array, from_string, from_urn, namespace_dns, nil, to_urn,
}
import dream_uuid/support.{new_seed, random_blocks}
import gleam/int
import gleam/io.{println}
import gleam/list.{count, map}
import gleam/result.{unwrap}
import gleam/string.{inspect, uppercase}

const canonical = "f81d4fae-7dec-11d0-a765-00a0c91e6bf6"

/// The 16 bytes of `canonical`.
const canonical_bytes = <<
  0xf81d4fae:32, 0x7dec11d0:32, 0xa76500a0:32, 0xc91e6bf6:32,
>>

pub fn tests() -> TestSuite {
  describe("the text forms", [
    group("from_string", from_string_tests()),
    group("from_urn", from_urn_tests()),
    group("to_string and to_urn", print_tests()),
    group("random round trips", round_trip_tests()),
  ])
}

fn from_string_tests() -> List(UnitNode) {
  let accepted = Ok(unwrap(from_bit_array(canonical_bytes), nil))
  map(
    [
      #("canonical lowercase", canonical, accepted),
      #("uppercase", uppercase(canonical), accepted),
      #("mixed case", "F81d4FaE-7DeC-11d0-A765-00a0C91e6Bf6", accepted),
      #("the URN form", "urn:uuid:" <> canonical, Error(WrongLength(45))),
      #("braces", "{" <> canonical <> "}", Error(WrongLength(38))),
      #(
        "32 digits with no hyphens",
        "f81d4fae7dec11d0a76500a0c91e6bf6",
        Error(WrongLength(32)),
      ),
      #(
        "a hyphen in another position",
        "f81d-4fae7dec-11d0-a765-00a0c91e6bf6",
        Error(InvalidCharacter(4, "-")),
      ),
      #("a space at the start", " " <> canonical, Error(WrongLength(37))),
      #("a space at the end", canonical <> " ", Error(WrongLength(37))),
      #("empty text", "", Error(WrongLength(0))),
      #(
        "a digit where a hyphen must be",
        "f81d4fae07dec-11d0-a765-00a0c91e6bf6",
        Error(InvalidCharacter(8, "0")),
      ),
      #(
        "a letter that is not hexadecimal",
        "6ba7b810-9dad-11d1-80b4-00c04fd430cZ",
        Error(InvalidCharacter(35, "Z")),
      ),
      #(
        "a character that is not ASCII",
        "é81d4fae-7dec-11d0-a765-00a0c91e6bf6",
        Error(InvalidCharacter(0, "é")),
      ),
      #(
        "a hyphen missing at position 23",
        "f81d4fae-7dec-11d0-a765000a0c91e6bf6",
        Error(InvalidCharacter(23, "0")),
      ),
    ],
    fn(example) {
      let #(name, text, expected) = example
      parse_test(name, from_string, text, expected)
    },
  )
}

fn from_urn_tests() -> List(UnitNode) {
  let accepted = Ok(unwrap(from_bit_array(canonical_bytes), nil))
  map(
    [
      #("a lowercase URN", "urn:uuid:" <> canonical, accepted),
      #("an uppercase prefix", "URN:UUID:" <> canonical, accepted),
      #("an uppercase URN", uppercase("urn:uuid:" <> canonical), accepted),
      #("the canonical form", canonical, Error(MissingUrnPrefix)),
      #("empty text", "", Error(MissingUrnPrefix)),
      #("another prefix", "urn:oid:1.3.6.1", Error(MissingUrnPrefix)),
      #("a short UUID", "urn:uuid:f81d4fae", Error(WrongLength(17))),
      #(
        "braces after the prefix",
        "urn:uuid:{" <> canonical <> "}",
        Error(WrongLength(47)),
      ),
      #(
        "a letter that is not hexadecimal",
        "urn:uuid:f81d4fae-7dec-11d0-a765-00a0c91e6bfg",
        Error(InvalidCharacter(44, "g")),
      ),
      #(
        "a hyphen in another position",
        "urn:uuid:f81d-4fae7dec-11d0-a765-00a0c91e6bf6",
        Error(InvalidCharacter(13, "-")),
      ),
    ],
    fn(example) {
      let #(name, text, expected) = example
      parse_test(name, from_urn, text, expected)
    },
  )
}

fn parse_test(
  name: String,
  parse: fn(String) -> Result(Uuid, ParseError),
  text: String,
  expected: Result(Uuid, ParseError),
) -> UnitNode {
  it(name <> " gives " <> inspect(expected), fn() {
    // Act
    let result = parse(text)

    // Assert
    result
    |> should
    |> be_equal(expected)
    |> or_fail_with("Expected " <> inspect(expected))
  })
}

fn print_tests() -> List(UnitNode) {
  [
    it("to_string gives lowercase text", fn() {
      // Arrange
      let uuid = unwrap(from_string(uppercase(canonical)), nil)

      // Act
      let text = dream_uuid.to_string(uuid)

      // Assert
      text
      |> should
      |> be_equal(canonical)
      |> or_fail_with("Expected " <> canonical)
    }),
    it("to_urn gives the lowercase URN form", fn() {
      // Act
      let text = to_urn(namespace_dns)

      // Assert
      text
      |> should
      |> be_equal("urn:uuid:6ba7b810-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected urn:uuid:6ba7b810-9dad-11d1-80b4-00c04fd430c8")
    }),
  ]
}

fn round_trip_tests() -> List(UnitNode) {
  map(
    [
      #("lowercase text", fn(uuid) { from_string(dream_uuid.to_string(uuid)) }),
      #("uppercase text", fn(uuid) {
        from_string(uppercase(dream_uuid.to_string(uuid)))
      }),
      #("the URN form", fn(uuid) { from_urn(to_urn(uuid)) }),
      #("the uppercase URN form", fn(uuid) { from_urn(uppercase(to_urn(uuid))) }),
    ],
    fn(example) {
      let #(name, round_trip) = example
      it("10,000 random values come back from " <> name, fn() {
        // Arrange
        let seed = new_seed()
        println("seed for " <> name <> ": " <> int.to_string(seed))
        let uuids =
          random_blocks(seed, 10_000)
          |> map(fn(bytes) { unwrap(from_bit_array(bytes), nil) })

        // Act
        let wrong = count(uuids, fn(uuid) { round_trip(uuid) != Ok(uuid) })

        // Assert
        wrong
        |> should
        |> be_equal(0)
        |> or_fail_with("Expected 0 values that change")
      })
    },
  )
}
