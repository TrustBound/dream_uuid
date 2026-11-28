//// Tests for the code of the docs: each file of `test/snippets` that the
//// README and the guide show.

import dream_test/matchers.{
  be_equal, be_error, be_none, be_ok, be_some, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  InvalidCharacter, MissingUrnPrefix, V7, WrongLength, from_string, max, nil,
  v1_from, v6_from, v8, version,
}
import fixtures/new_seed.{new_seed}
import fixtures/random_uuids.{random_uuids}
import gleam/int
import gleam/io.{println}
import gleam/result.{unwrap}
import gleam/time/timestamp.{from_unix_seconds}
import matchers/keep_youid_text.{keep_youid_text}
import matchers/survive_youid_round_trip.{survive_youid_round_trip}
import snippets/created_at.{created_at}
import snippets/from_fields.{rfc_v7}
import snippets/name_based.{id_of_url}
import snippets/parse_error.{explain}
import snippets/quick_start.{new_id, read_id}
import youid/uuid as youid

pub fn tests() -> TestSuite {
  describe("the examples in the guide", [
    group("the quick start in the guide", quick_start_tests()),
    group("the reading errors example in the guide", parse_error_tests()),
    group("the name-based example in the guide", [
      it("makes the name-based UUID using SHA-1 of a web address", fn() {
        // Act
        let text = dream_uuid.to_string(id_of_url("https://www.example.com/"))

        // Assert
        text
        |> should
        |> be_equal("3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559")
        |> or_fail_with("Expected 3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559")
      }),
    ]),
    group("the building from fields example in the guide", [
      it("builds the time-ordered UUID of RFC 9562", fn() {
        // Act
        let text = rfc_v7() |> result.map(dream_uuid.to_string)

        // Assert
        text
        |> should
        |> be_ok()
        |> be_equal("017f22e2-79b0-7cc3-98c4-dc0c0c07398f")
        |> or_fail_with("Expected Ok(\"017f22e2-79b0-7cc3-98c4-dc0c0c07398f\")")
      }),
    ]),
    group("the creation time example in the guide", created_at_tests()),
    group("the youid example in the guide", youid_tests()),
  ])
}

fn quick_start_tests() -> List(UnitNode) {
  [
    it("the guide's new_id example makes a time-ordered UUID", fn() {
      // Act
      let found = new_id() |> from_string |> result.map(version)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal(V7)
      |> or_fail_with("Expected Ok(V7)")
    }),
    it("the guide's read_id example reads a UUID written in capitals", fn() {
      // Act
      let found =
        read_id("6BA7B810-9DAD-11D1-80B4-00C04FD430C8")
        |> result.map(dream_uuid.to_string)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal("6ba7b810-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected the DNS namespace")
    }),
    it("the guide's read_id example refuses a UUID in braces", fn() {
      // Act
      let found = read_id("{6ba7b810-9dad-11d1-80b4-00c04fd430c8}")

      // Assert
      found
      |> should
      |> be_error()
      |> be_equal(WrongLength(38))
      |> or_fail_with("Expected Error(WrongLength(38))")
    }),
  ]
}

fn parse_error_tests() -> List(UnitNode) {
  [
    it("explains that a UUID has 36 characters when the text has 10", fn() {
      // Act
      let text = explain(WrongLength(10))

      // Assert
      text
      |> should
      |> be_equal("a UUID has 36 characters, and this text has 10")
      |> or_fail_with("Expected a UUID has 36 characters, and this text has 10")
    }),
    it("explains that the character Z at position 35 is not permitted", fn() {
      // Act
      let text = explain(InvalidCharacter(35, "Z"))

      // Assert
      text
      |> should
      |> be_equal("the character Z at position 35 is not permitted")
      |> or_fail_with(
        "Expected the character Z at position 35 is not permitted",
      )
    }),
    it("explains that a URN starts with urn:uuid:", fn() {
      // Act
      let text = explain(MissingUrnPrefix)

      // Assert
      text
      |> should
      |> be_equal("a URN starts with urn:uuid:")
      |> or_fail_with("Expected a URN starts with urn:uuid:")
    }),
  ]
}

fn created_at_tests() -> List(UnitNode) {
  [
    it("gives the creation time of the time-ordered UUID of RFC 9562", fn() {
      // Arrange
      let uuid = unwrap(rfc_v7(), nil)

      // Act
      let found = created_at(uuid)

      // Assert
      found
      |> should
      |> be_some()
      |> be_equal(from_unix_seconds(1_645_557_742))
      |> or_fail_with("Expected 2022-02-22T19:22:22Z")
    }),
    it("gives no creation time for the nil UUID", fn() {
      // Act
      let found = created_at(nil)

      // Assert
      found |> should |> be_none() |> or_fail_with("Expected None")
    }),
  ]
}

fn youid_tests() -> List(UnitNode) {
  let timestamp = <<0x1EC9414:28, 0xC232AB00:32>>
  [
    it(
      "keeps the bytes of 1,000 random UUIDs and of the nil, max, version 6 and custom UUIDs when passed through youid",
      fn() {
        // Arrange
        let seed = new_seed()
        println("seed for youid: " <> int.to_string(seed))
        let random_uuids = random_uuids(seed, 1000)
        let uuids = [
          nil,
          max,
          unwrap(v6_from(timestamp, 0x33C8, 0x9F6BDECED846), nil),
          unwrap(
            v8(<<0x2489E9AD:32, 0x2EE20E00:32, 0x0EC932D5:32, 0xF69181C0:32>>),
            nil,
          ),
          unwrap(v1_from(timestamp, 0x33C8, 0x9F6BDECED846), nil),
          ..random_uuids
        ]

        // Assert
        uuids
        |> should
        |> survive_youid_round_trip()
        |> or_fail_with("Expected each UUID back through youid")
      },
    ),
    it(
      "keeps the text of version 1, random and time-ordered UUIDs made by youid",
      fn() {
        // Arrange
        let uuids = [youid.v1(), youid.v4(), youid.v7()]

        // Assert
        uuids
        |> should
        |> keep_youid_text()
        |> or_fail_with("Expected each youid UUID to keep its text")
      },
    ),
  ]
}
