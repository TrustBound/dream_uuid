//// Tests for the code of the docs: each file of `test/snippets` that the
//// README and the guide show.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  InvalidCharacter, MissingUrnPrefix, V7, WrongLength, from_bit_array,
  from_string, max, nil, v1_from, v6_from, v8, version,
}
import dream_uuid/support.{new_seed, random_blocks}
import gleam/int
import gleam/io.{println}
import gleam/list.{append, count}
import gleam/option.{None, Some}
import gleam/result.{replace_error, try, unwrap}
import gleam/string.{lowercase}
import gleam/time/timestamp.{from_unix_seconds}
import snippets/created_at.{created_at}
import snippets/from_fields.{rfc_v7}
import snippets/name_based.{id_of_url}
import snippets/parse_error.{explain}
import snippets/quick_start.{new_id, read_id}
import snippets/youid_interop.{from_youid, to_youid}
import youid/uuid as youid

pub fn tests() -> TestSuite {
  describe("the code of the docs", [
    group("quick_start.gleam", quick_start_tests()),
    group("parse_error.gleam", parse_error_tests()),
    group("name_based.gleam", [
      it("gives the v5 UUID of the URL", fn() {
        // Act
        let text = dream_uuid.to_string(id_of_url("https://www.example.com/"))

        // Assert
        text
        |> should
        |> be_equal("3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559")
        |> or_fail_with("Expected 3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559")
      }),
    ]),
    group("from_fields.gleam", [
      it("gives the A.6 vector", fn() {
        // Act
        let text = rfc_v7() |> result.map(dream_uuid.to_string)

        // Assert
        text
        |> should
        |> be_equal(Ok("017f22e2-79b0-7cc3-98c4-dc0c0c07398f"))
        |> or_fail_with("Expected Ok(\"017f22e2-79b0-7cc3-98c4-dc0c0c07398f\")")
      }),
    ]),
    group("created_at.gleam", created_at_tests()),
    group("youid_interop.gleam", youid_tests()),
  ])
}

fn quick_start_tests() -> List(UnitNode) {
  [
    it("new_id gives the text of a v7 UUID", fn() {
      // Act
      let found = new_id() |> from_string |> result.map(version)

      // Assert
      found |> should |> be_equal(Ok(V7)) |> or_fail_with("Expected Ok(V7)")
    }),
    it("read_id reads uppercase text", fn() {
      // Act
      let found =
        read_id("6BA7B810-9DAD-11D1-80B4-00C04FD430C8")
        |> result.map(dream_uuid.to_string)

      // Assert
      found
      |> should
      |> be_equal(Ok("6ba7b810-9dad-11d1-80b4-00c04fd430c8"))
      |> or_fail_with("Expected the DNS namespace")
    }),
    it("read_id refuses braces", fn() {
      // Act
      let found = read_id("{6ba7b810-9dad-11d1-80b4-00c04fd430c8}")

      // Assert
      found
      |> should
      |> be_equal(Error(WrongLength(38)))
      |> or_fail_with("Expected Error(WrongLength(38))")
    }),
  ]
}

fn parse_error_tests() -> List(UnitNode) {
  [
    it("explains a UUID has 36 characters, and this text has 10", fn() {
      // Act
      let text = explain(WrongLength(10))

      // Assert
      text
      |> should
      |> be_equal("a UUID has 36 characters, and this text has 10")
      |> or_fail_with("Expected a UUID has 36 characters, and this text has 10")
    }),
    it("explains the character Z at position 35 is not permitted", fn() {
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
    it("explains a URN starts with urn:uuid:", fn() {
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
    it("gives the time of the A.6 vector", fn() {
      // Arrange
      let uuid = unwrap(rfc_v7(), nil)

      // Act
      let found = created_at(uuid)

      // Assert
      found
      |> should
      |> be_equal(Some(from_unix_seconds(1_645_557_742)))
      |> or_fail_with("Expected 2022-02-22T19:22:22Z")
    }),
    it("gives None for the nil UUID", fn() {
      // Act
      let found = created_at(nil)

      // Assert
      found |> should |> be_equal(None) |> or_fail_with("Expected None")
    }),
  ]
}

fn youid_tests() -> List(UnitNode) {
  let timestamp = <<0x1EC9414:28, 0xC232AB00:32>>
  [
    it("1,000 random values, nil, max, v6 and v8 keep their bytes", fn() {
      // Arrange
      let seed = new_seed()
      println("seed for youid: " <> int.to_string(seed))
      let fixed = [
        nil,
        max,
        unwrap(v6_from(timestamp, 0x33C8, 0x9F6BDECED846), nil),
        unwrap(
          v8(<<0x2489E9AD:32, 0x2EE20E00:32, 0x0EC932D5:32, 0xF69181C0:32>>),
          nil,
        ),
        unwrap(v1_from(timestamp, 0x33C8, 0x9F6BDECED846), nil),
      ]
      let uuids =
        append(
          fixed,
          random_blocks(seed, 1000)
            |> list.map(fn(bytes) { unwrap(from_bit_array(bytes), nil) }),
        )

      // Act
      let wrong =
        count(uuids, fn(uuid) {
          {
            use other <- try(to_youid(uuid) |> replace_error(WrongLength(0)))
            from_youid(other)
          }
          != Ok(uuid)
        })

      // Assert
      wrong
      |> should
      |> be_equal(0)
      |> or_fail_with("Expected 0 values that change")
    }),
    it("youid v1, v4 and v7 keep their text", fn() {
      // Arrange
      let uuids = [youid.v1(), youid.v4(), youid.v7()]

      // Act
      let wrong =
        count(uuids, fn(uuid) {
          result.map(from_youid(uuid), dream_uuid.to_string)
          != Ok(lowercase(youid.to_string(uuid)))
        })

      // Assert
      wrong
      |> should
      |> be_equal(0)
      |> or_fail_with("Expected 0 values that change")
    }),
  ]
}
