//// The text forms: the parse rules with their exact errors, the URN form,
//// and random round trips through text.

import dream_test/matchers.{be_equal, be_error, be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  InvalidCharacter, MissingUrnPrefix, WrongLength, namespace_dns, parse_bytes,
  parse_string, parse_urn, to_urn_string,
}
import fixtures/new_seed.{new_seed}
import fixtures/random_uuids.{random_uuids}
import fixtures/required_uuid.{require_uuid}
import gleam/int
import gleam/io.{println}
import gleam/string.{uppercase}
import matchers/survive_text_round_trip.{survive_text_round_trip}
import matchers/survive_uppercase_text_round_trip.{
  survive_uppercase_text_round_trip,
}
import matchers/survive_uppercase_urn_round_trip.{
  survive_uppercase_urn_round_trip,
}
import matchers/survive_urn_round_trip.{survive_urn_round_trip}

const canonical = "f81d4fae-7dec-11d0-a765-00a0c91e6bf6"

/// The 16 bytes of `canonical`.
const canonical_bytes = <<
  0xf81d4fae:32, 0x7dec11d0:32, 0xa76500a0:32, 0xc91e6bf6:32,
>>

pub fn tests() -> TestSuite {
  describe("the text forms", [
    group("reading a UUID from text", from_string_tests()),
    group("reading a UUID from a URN", from_urn_tests()),
    group("writing a UUID as text", print_tests()),
    group("random UUIDs written and read back", round_trip_tests()),
  ])
}

fn from_string_tests() -> List(UnitNode) {
  [
    it("reads a UUID written in lowercase", fn() {
      // Act
      let result = parse_string(canonical)

      // Assert
      result
      |> should
      |> be_ok()
      |> be_equal(require_uuid(parse_bytes(canonical_bytes)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("reads a UUID written in capitals", fn() {
      // Act
      let result = parse_string(uppercase(canonical))

      // Assert
      result
      |> should
      |> be_ok()
      |> be_equal(require_uuid(parse_bytes(canonical_bytes)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("reads a UUID written in mixed case", fn() {
      // Act
      let result = parse_string("F81d4FaE-7DeC-11d0-A765-00a0C91e6Bf6")

      // Assert
      result
      |> should
      |> be_ok()
      |> be_equal(require_uuid(parse_bytes(canonical_bytes)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("refuses a URN and says the text is too long", fn() {
      // Act
      let result = parse_string("urn:uuid:" <> canonical)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(WrongLength(45))
      |> or_fail_with("Expected Error(WrongLength(45))")
    }),
    it("refuses a UUID in braces and says the text is too long", fn() {
      // Act
      let result = parse_string("{" <> canonical <> "}")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(WrongLength(38))
      |> or_fail_with("Expected Error(WrongLength(38))")
    }),
    it("refuses 32 digits without hyphens and says the text is too short", fn() {
      // Act
      let result = parse_string("f81d4fae7dec11d0a76500a0c91e6bf6")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(WrongLength(32))
      |> or_fail_with("Expected Error(WrongLength(32))")
    }),
    it("refuses a hyphen in the wrong place and says where it is", fn() {
      // Act
      let result = parse_string("f81d-4fae7dec-11d0-a765-00a0c91e6bf6")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(InvalidCharacter(4, "-"))
      |> or_fail_with("Expected Error(InvalidCharacter(4, \"-\"))")
    }),
    it("refuses a space at the start and says the text is too long", fn() {
      // Act
      let result = parse_string(" " <> canonical)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(WrongLength(37))
      |> or_fail_with("Expected Error(WrongLength(37))")
    }),
    it("refuses a space at the end and says the text is too long", fn() {
      // Act
      let result = parse_string(canonical <> " ")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(WrongLength(37))
      |> or_fail_with("Expected Error(WrongLength(37))")
    }),
    it("refuses empty text and says the text is too short", fn() {
      // Act
      let result = parse_string("")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(WrongLength(0))
      |> or_fail_with("Expected Error(WrongLength(0))")
    }),
    it("refuses a digit where a hyphen belongs and says where it is", fn() {
      // Act
      let result = parse_string("f81d4fae07dec-11d0-a765-00a0c91e6bf6")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(InvalidCharacter(8, "0"))
      |> or_fail_with("Expected Error(InvalidCharacter(8, \"0\"))")
    }),
    it("refuses a letter that is not a hex digit and says where it is", fn() {
      // Act
      let result = parse_string("6ba7b810-9dad-11d1-80b4-00c04fd430cZ")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(InvalidCharacter(35, "Z"))
      |> or_fail_with("Expected Error(InvalidCharacter(35, \"Z\"))")
    }),
    it("refuses a character that is not ASCII and says where it is", fn() {
      // Act
      let result = parse_string("é81d4fae-7dec-11d0-a765-00a0c91e6bf6")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(InvalidCharacter(0, "é"))
      |> or_fail_with("Expected Error(InvalidCharacter(0, \"é\"))")
    }),
    it(
      "refuses a missing hyphen before the last group and says where it is",
      fn() {
        // Act
        let result = parse_string("f81d4fae-7dec-11d0-a765000a0c91e6bf6")

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(InvalidCharacter(23, "0"))
        |> or_fail_with("Expected Error(InvalidCharacter(23, \"0\"))")
      },
    ),
  ]
}

fn from_urn_tests() -> List(UnitNode) {
  [
    it("reads a URN written in lowercase", fn() {
      // Act
      let result = parse_urn("urn:uuid:" <> canonical)

      // Assert
      result
      |> should
      |> be_ok()
      |> be_equal(require_uuid(parse_bytes(canonical_bytes)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("reads a URN whose prefix is in capitals", fn() {
      // Act
      let result = parse_urn("URN:UUID:" <> canonical)

      // Assert
      result
      |> should
      |> be_ok()
      |> be_equal(require_uuid(parse_bytes(canonical_bytes)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("reads a URN written in capitals", fn() {
      // Act
      let result = parse_urn(uppercase("urn:uuid:" <> canonical))

      // Assert
      result
      |> should
      |> be_ok()
      |> be_equal(require_uuid(parse_bytes(canonical_bytes)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("refuses a plain UUID with no URN prefix", fn() {
      // Act
      let result = parse_urn(canonical)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(MissingUrnPrefix)
      |> or_fail_with("Expected Error(MissingUrnPrefix)")
    }),
    it("refuses empty text because it has no URN prefix", fn() {
      // Act
      let result = parse_urn("")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(MissingUrnPrefix)
      |> or_fail_with("Expected Error(MissingUrnPrefix)")
    }),
    it("refuses text that starts with another prefix", fn() {
      // Act
      let result = parse_urn("urn:oid:1.3.6.1")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(MissingUrnPrefix)
      |> or_fail_with("Expected Error(MissingUrnPrefix)")
    }),
    it("refuses a URN with a short UUID and says the text is too short", fn() {
      // Act
      let result = parse_urn("urn:uuid:f81d4fae")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(WrongLength(17))
      |> or_fail_with("Expected Error(WrongLength(17))")
    }),
    it("refuses braces after the prefix and says the text is too long", fn() {
      // Act
      let result = parse_urn("urn:uuid:{" <> canonical <> "}")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(WrongLength(47))
      |> or_fail_with("Expected Error(WrongLength(47))")
    }),
    it("refuses a letter that is not a hex digit and says where it is", fn() {
      // Act
      let result = parse_urn("urn:uuid:f81d4fae-7dec-11d0-a765-00a0c91e6bfg")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(InvalidCharacter(44, "g"))
      |> or_fail_with("Expected Error(InvalidCharacter(44, \"g\"))")
    }),
    it("refuses a hyphen in the wrong place and says where it is", fn() {
      // Act
      let result = parse_urn("urn:uuid:f81d-4fae7dec-11d0-a765-00a0c91e6bf6")

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(InvalidCharacter(13, "-"))
      |> or_fail_with("Expected Error(InvalidCharacter(13, \"-\"))")
    }),
  ]
}

fn print_tests() -> List(UnitNode) {
  [
    it("writes a UUID in lowercase", fn() {
      // Arrange
      let uuid = require_uuid(parse_string(uppercase(canonical)))

      // Act
      let text = dream_uuid.to_string(uuid)

      // Assert
      text
      |> should
      |> be_equal(canonical)
      |> or_fail_with("Expected " <> canonical)
    }),
    it("writes a UUID as a lowercase URN", fn() {
      // Act
      let text = to_urn_string(namespace_dns)

      // Assert
      text
      |> should
      |> be_equal("urn:uuid:6ba7b810-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected urn:uuid:6ba7b810-9dad-11d1-80b4-00c04fd430c8")
    }),
  ]
}

fn round_trip_tests() -> List(UnitNode) {
  [
    it("reads back 10,000 random UUIDs written in lowercase", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for lowercase text: " <> int.to_string(seed))

      // Act
      let uuids = random_uuids(seed, 10_000)

      // Assert
      uuids
      |> should
      |> survive_text_round_trip()
      |> or_fail_with("Expected each UUID back from lowercase text")
    }),
    it("reads back 10,000 random UUIDs written in capitals", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for uppercase text: " <> int.to_string(seed))

      // Act
      let uuids = random_uuids(seed, 10_000)

      // Assert
      uuids
      |> should
      |> survive_uppercase_text_round_trip()
      |> or_fail_with("Expected each UUID back from uppercase text")
    }),
    it("reads back 10,000 random UUIDs written as URNs", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for the URN form: " <> int.to_string(seed))

      // Act
      let uuids = random_uuids(seed, 10_000)

      // Assert
      uuids
      |> should
      |> survive_urn_round_trip()
      |> or_fail_with("Expected each UUID back from the URN form")
    }),
    it("reads back 10,000 random UUIDs written as URNs in capitals", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for the uppercase URN form: " <> int.to_string(seed))

      // Act
      let uuids = random_uuids(seed, 10_000)

      // Assert
      uuids
      |> should
      |> survive_uppercase_urn_round_trip()
      |> or_fail_with("Expected each UUID back from the uppercase URN form")
    }),
  ]
}
