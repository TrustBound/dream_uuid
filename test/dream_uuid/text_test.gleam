//// The text forms: the parse rules with their exact errors, the URN form,
//// and random round trips through text.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  InvalidCharacter, MissingUrnPrefix, WrongLength, from_bit_array, from_string,
  from_urn, namespace_dns, nil, to_urn,
}
import dream_uuid/support.{new_seed, random_blocks}
import gleam/int
import gleam/io.{println}
import gleam/list.{count, map}
import gleam/result.{unwrap}
import gleam/string.{uppercase}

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
  [
    it("canonical lowercase gives Ok(the UUID)", fn() {
      // Act
      let result = from_string(canonical)

      // Assert
      result
      |> should
      |> be_equal(Ok(unwrap(from_bit_array(canonical_bytes), nil)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("uppercase gives Ok(the UUID)", fn() {
      // Act
      let result = from_string(uppercase(canonical))

      // Assert
      result
      |> should
      |> be_equal(Ok(unwrap(from_bit_array(canonical_bytes), nil)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("mixed case gives Ok(the UUID)", fn() {
      // Act
      let result = from_string("F81d4FaE-7DeC-11d0-A765-00a0C91e6Bf6")

      // Assert
      result
      |> should
      |> be_equal(Ok(unwrap(from_bit_array(canonical_bytes), nil)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("the URN form gives Error(WrongLength(45))", fn() {
      // Act
      let result = from_string("urn:uuid:" <> canonical)

      // Assert
      result
      |> should
      |> be_equal(Error(WrongLength(45)))
      |> or_fail_with("Expected Error(WrongLength(45))")
    }),
    it("braces gives Error(WrongLength(38))", fn() {
      // Act
      let result = from_string("{" <> canonical <> "}")

      // Assert
      result
      |> should
      |> be_equal(Error(WrongLength(38)))
      |> or_fail_with("Expected Error(WrongLength(38))")
    }),
    it("32 digits with no hyphens gives Error(WrongLength(32))", fn() {
      // Act
      let result = from_string("f81d4fae7dec11d0a76500a0c91e6bf6")

      // Assert
      result
      |> should
      |> be_equal(Error(WrongLength(32)))
      |> or_fail_with("Expected Error(WrongLength(32))")
    }),
    it(
      "a hyphen in another position gives Error(InvalidCharacter(4, \"-\"))",
      fn() {
        // Act
        let result = from_string("f81d-4fae7dec-11d0-a765-00a0c91e6bf6")

        // Assert
        result
        |> should
        |> be_equal(Error(InvalidCharacter(4, "-")))
        |> or_fail_with("Expected Error(InvalidCharacter(4, \"-\"))")
      },
    ),
    it("a space at the start gives Error(WrongLength(37))", fn() {
      // Act
      let result = from_string(" " <> canonical)

      // Assert
      result
      |> should
      |> be_equal(Error(WrongLength(37)))
      |> or_fail_with("Expected Error(WrongLength(37))")
    }),
    it("a space at the end gives Error(WrongLength(37))", fn() {
      // Act
      let result = from_string(canonical <> " ")

      // Assert
      result
      |> should
      |> be_equal(Error(WrongLength(37)))
      |> or_fail_with("Expected Error(WrongLength(37))")
    }),
    it("empty text gives Error(WrongLength(0))", fn() {
      // Act
      let result = from_string("")

      // Assert
      result
      |> should
      |> be_equal(Error(WrongLength(0)))
      |> or_fail_with("Expected Error(WrongLength(0))")
    }),
    it(
      "a digit where a hyphen must be gives Error(InvalidCharacter(8, \"0\"))",
      fn() {
        // Act
        let result = from_string("f81d4fae07dec-11d0-a765-00a0c91e6bf6")

        // Assert
        result
        |> should
        |> be_equal(Error(InvalidCharacter(8, "0")))
        |> or_fail_with("Expected Error(InvalidCharacter(8, \"0\"))")
      },
    ),
    it(
      "a letter that is not hexadecimal gives Error(InvalidCharacter(35, \"Z\"))",
      fn() {
        // Act
        let result = from_string("6ba7b810-9dad-11d1-80b4-00c04fd430cZ")

        // Assert
        result
        |> should
        |> be_equal(Error(InvalidCharacter(35, "Z")))
        |> or_fail_with("Expected Error(InvalidCharacter(35, \"Z\"))")
      },
    ),
    it(
      "a character that is not ASCII gives Error(InvalidCharacter(0, \"é\"))",
      fn() {
        // Act
        let result = from_string("é81d4fae-7dec-11d0-a765-00a0c91e6bf6")

        // Assert
        result
        |> should
        |> be_equal(Error(InvalidCharacter(0, "é")))
        |> or_fail_with("Expected Error(InvalidCharacter(0, \"é\"))")
      },
    ),
    it(
      "a hyphen missing at position 23 gives Error(InvalidCharacter(23, \"0\"))",
      fn() {
        // Act
        let result = from_string("f81d4fae-7dec-11d0-a765000a0c91e6bf6")

        // Assert
        result
        |> should
        |> be_equal(Error(InvalidCharacter(23, "0")))
        |> or_fail_with("Expected Error(InvalidCharacter(23, \"0\"))")
      },
    ),
  ]
}

fn from_urn_tests() -> List(UnitNode) {
  [
    it("a lowercase URN gives Ok(the UUID)", fn() {
      // Act
      let result = from_urn("urn:uuid:" <> canonical)

      // Assert
      result
      |> should
      |> be_equal(Ok(unwrap(from_bit_array(canonical_bytes), nil)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("an uppercase prefix gives Ok(the UUID)", fn() {
      // Act
      let result = from_urn("URN:UUID:" <> canonical)

      // Assert
      result
      |> should
      |> be_equal(Ok(unwrap(from_bit_array(canonical_bytes), nil)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("an uppercase URN gives Ok(the UUID)", fn() {
      // Act
      let result = from_urn(uppercase("urn:uuid:" <> canonical))

      // Assert
      result
      |> should
      |> be_equal(Ok(unwrap(from_bit_array(canonical_bytes), nil)))
      |> or_fail_with("Expected Ok(the UUID)")
    }),
    it("the canonical form gives Error(MissingUrnPrefix)", fn() {
      // Act
      let result = from_urn(canonical)

      // Assert
      result
      |> should
      |> be_equal(Error(MissingUrnPrefix))
      |> or_fail_with("Expected Error(MissingUrnPrefix)")
    }),
    it("empty text gives Error(MissingUrnPrefix)", fn() {
      // Act
      let result = from_urn("")

      // Assert
      result
      |> should
      |> be_equal(Error(MissingUrnPrefix))
      |> or_fail_with("Expected Error(MissingUrnPrefix)")
    }),
    it("another prefix gives Error(MissingUrnPrefix)", fn() {
      // Act
      let result = from_urn("urn:oid:1.3.6.1")

      // Assert
      result
      |> should
      |> be_equal(Error(MissingUrnPrefix))
      |> or_fail_with("Expected Error(MissingUrnPrefix)")
    }),
    it("a short UUID gives Error(WrongLength(17))", fn() {
      // Act
      let result = from_urn("urn:uuid:f81d4fae")

      // Assert
      result
      |> should
      |> be_equal(Error(WrongLength(17)))
      |> or_fail_with("Expected Error(WrongLength(17))")
    }),
    it("braces after the prefix gives Error(WrongLength(47))", fn() {
      // Act
      let result = from_urn("urn:uuid:{" <> canonical <> "}")

      // Assert
      result
      |> should
      |> be_equal(Error(WrongLength(47)))
      |> or_fail_with("Expected Error(WrongLength(47))")
    }),
    it(
      "a letter that is not hexadecimal gives Error(InvalidCharacter(44, \"g\"))",
      fn() {
        // Act
        let result = from_urn("urn:uuid:f81d4fae-7dec-11d0-a765-00a0c91e6bfg")

        // Assert
        result
        |> should
        |> be_equal(Error(InvalidCharacter(44, "g")))
        |> or_fail_with("Expected Error(InvalidCharacter(44, \"g\"))")
      },
    ),
    it(
      "a hyphen in another position gives Error(InvalidCharacter(13, \"-\"))",
      fn() {
        // Act
        let result = from_urn("urn:uuid:f81d-4fae7dec-11d0-a765-00a0c91e6bf6")

        // Assert
        result
        |> should
        |> be_equal(Error(InvalidCharacter(13, "-")))
        |> or_fail_with("Expected Error(InvalidCharacter(13, \"-\"))")
      },
    ),
  ]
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
  [
    it("10,000 random values come back from lowercase text", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for lowercase text: " <> int.to_string(seed))
      let uuids =
        random_blocks(seed, 10_000)
        |> map(fn(bytes) { unwrap(from_bit_array(bytes), nil) })

      // Act
      let wrong =
        count(uuids, fn(uuid) {
          from_string(dream_uuid.to_string(uuid)) != Ok(uuid)
        })

      // Assert
      wrong
      |> should
      |> be_equal(0)
      |> or_fail_with("Expected 0 values that change")
    }),
    it("10,000 random values come back from uppercase text", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for uppercase text: " <> int.to_string(seed))
      let uuids =
        random_blocks(seed, 10_000)
        |> map(fn(bytes) { unwrap(from_bit_array(bytes), nil) })

      // Act
      let wrong =
        count(uuids, fn(uuid) {
          from_string(uppercase(dream_uuid.to_string(uuid))) != Ok(uuid)
        })

      // Assert
      wrong
      |> should
      |> be_equal(0)
      |> or_fail_with("Expected 0 values that change")
    }),
    it("10,000 random values come back from the URN form", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for the URN form: " <> int.to_string(seed))
      let uuids =
        random_blocks(seed, 10_000)
        |> map(fn(bytes) { unwrap(from_bit_array(bytes), nil) })

      // Act
      let wrong = count(uuids, fn(uuid) { from_urn(to_urn(uuid)) != Ok(uuid) })

      // Assert
      wrong
      |> should
      |> be_equal(0)
      |> or_fail_with("Expected 0 values that change")
    }),
    it("10,000 random values come back from the uppercase URN form", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for the uppercase URN form: " <> int.to_string(seed))
      let uuids =
        random_blocks(seed, 10_000)
        |> map(fn(bytes) { unwrap(from_bit_array(bytes), nil) })

      // Act
      let wrong =
        count(uuids, fn(uuid) { from_urn(uppercase(to_urn(uuid))) != Ok(uuid) })

      // Assert
      wrong
      |> should
      |> be_equal(0)
      |> or_fail_with("Expected 0 values that change")
    }),
  ]
}
