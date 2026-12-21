//// Name-based UUIDs (v3 and v5), and the four namespaces.

import dream_test/matchers.{be_equal, be_error, be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  SizeError, create_v3_from_bytes, create_v5_from_bytes, namespace_dns,
  namespace_oid, namespace_url, namespace_x500, to_string, v3, v5,
}
import gleam/result

pub fn tests() -> TestSuite {
  describe("name-based UUIDs", [
    group("the standard namespaces", namespace_tests()),
    group("making name-based UUIDs", name_tests()),
    group("making name-based UUIDs from bytes", bytes_tests()),
  ])
}

fn namespace_tests() -> List(UnitNode) {
  [
    it("the DNS namespace is the standard one", fn() {
      // Act
      let text = to_string(namespace_dns)

      // Assert
      text
      |> should
      |> be_equal("6ba7b810-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected 6ba7b810-9dad-11d1-80b4-00c04fd430c8")
    }),
    it("the URL namespace is the standard one", fn() {
      // Act
      let text = to_string(namespace_url)

      // Assert
      text
      |> should
      |> be_equal("6ba7b811-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected 6ba7b811-9dad-11d1-80b4-00c04fd430c8")
    }),
    it("the OID namespace is the standard one", fn() {
      // Act
      let text = to_string(namespace_oid)

      // Assert
      text
      |> should
      |> be_equal("6ba7b812-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected 6ba7b812-9dad-11d1-80b4-00c04fd430c8")
    }),
    it("the X.500 namespace is the standard one", fn() {
      // Act
      let text = to_string(namespace_x500)

      // Assert
      text
      |> should
      |> be_equal("6ba7b814-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected 6ba7b814-9dad-11d1-80b4-00c04fd430c8")
    }),
  ]
}

/// The expected values come from Python's `uuid.uuid3` and `uuid.uuid5`.
fn name_tests() -> List(UnitNode) {
  [
    it("makes the name-based UUID using MD5 of a web address", fn() {
      // Act
      let text = to_string(v3(namespace_url, "https://www.example.com/"))

      // Assert
      text
      |> should
      |> be_equal("7fed185f-0864-319f-875b-a3d5458e30ac")
      |> or_fail_with("Expected 7fed185f-0864-319f-875b-a3d5458e30ac")
    }),
    it("makes the name-based UUID using SHA-1 of a web address", fn() {
      // Act
      let text = to_string(v5(namespace_url, "https://www.example.com/"))

      // Assert
      text
      |> should
      |> be_equal("3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559")
      |> or_fail_with("Expected 3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559")
    }),
    it("makes the name-based UUID using MD5 of an object identifier", fn() {
      // Act
      let text = to_string(v3(namespace_oid, "1.3.6.1"))

      // Assert
      text
      |> should
      |> be_equal("dd1a1cef-13d5-368a-ad82-eca71acd4cd1")
      |> or_fail_with("Expected dd1a1cef-13d5-368a-ad82-eca71acd4cd1")
    }),
    it("makes the name-based UUID using SHA-1 of an object identifier", fn() {
      // Act
      let text = to_string(v5(namespace_oid, "1.3.6.1"))

      // Assert
      text
      |> should
      |> be_equal("1447fa61-5277-5fef-a9b3-fbc6e44f4af3")
      |> or_fail_with("Expected 1447fa61-5277-5fef-a9b3-fbc6e44f4af3")
    }),
    it("makes the name-based UUID using MD5 of an X.500 name", fn() {
      // Act
      let text = to_string(v3(namespace_x500, "cn=John Doe, o=Example, c=US"))

      // Assert
      text
      |> should
      |> be_equal("b74298f0-a1bb-37ce-9e86-6495c204ba7f")
      |> or_fail_with("Expected b74298f0-a1bb-37ce-9e86-6495c204ba7f")
    }),
    it("makes the name-based UUID using SHA-1 of an X.500 name", fn() {
      // Act
      let text = to_string(v5(namespace_x500, "cn=John Doe, o=Example, c=US"))

      // Assert
      text
      |> should
      |> be_equal("d9f51aaa-053a-560c-8caa-603d691b2506")
      |> or_fail_with("Expected d9f51aaa-053a-560c-8caa-603d691b2506")
    }),
    it("makes the name-based UUID using MD5 of an empty name", fn() {
      // Act
      let text = to_string(v3(namespace_dns, ""))

      // Assert
      text
      |> should
      |> be_equal("c87ee674-4ddc-3efe-a74e-dfe25da5d7b3")
      |> or_fail_with("Expected c87ee674-4ddc-3efe-a74e-dfe25da5d7b3")
    }),
    it("makes the name-based UUID using SHA-1 of an empty name", fn() {
      // Act
      let text = to_string(v5(namespace_dns, ""))

      // Assert
      text
      |> should
      |> be_equal("4ebd0208-8328-5d69-8c44-ec50939c0967")
      |> or_fail_with("Expected 4ebd0208-8328-5d69-8c44-ec50939c0967")
    }),
    it(
      "makes the name-based UUID using MD5 of a name with non-ASCII characters",
      fn() {
        // Act
        let text = to_string(v3(namespace_dns, "ü日本"))

        // Assert
        text
        |> should
        |> be_equal("94d498d4-9acf-3470-b866-4959f781c79c")
        |> or_fail_with("Expected 94d498d4-9acf-3470-b866-4959f781c79c")
      },
    ),
    it(
      "makes the name-based UUID using SHA-1 of a name with non-ASCII characters",
      fn() {
        // Act
        let text = to_string(v5(namespace_dns, "ü日本"))

        // Assert
        text
        |> should
        |> be_equal("cb971737-bd27-5d7d-8810-7764487d03f1")
        |> or_fail_with("Expected cb971737-bd27-5d7d-8810-7764487d03f1")
      },
    ),
  ]
}

fn bytes_tests() -> List(UnitNode) {
  let bytes = <<0xff, 0x00, 0x80>>
  [
    it(
      "makes the same name-based UUID using MD5 from a name's bytes as from its text",
      fn() {
        // Act
        let found =
          create_v3_from_bytes(namespace_dns, <<"www.example.com":utf8>>)

        // Assert
        found
        |> should
        |> be_ok()
        |> be_equal(v3(namespace_dns, "www.example.com"))
        |> or_fail_with("Expected the A.2 vector")
      },
    ),
    it(
      "makes the same name-based UUID using SHA-1 from a name's bytes as from its text",
      fn() {
        // Act
        let found =
          create_v5_from_bytes(namespace_dns, <<"www.example.com":utf8>>)

        // Assert
        found
        |> should
        |> be_ok()
        |> be_equal(v5(namespace_dns, "www.example.com"))
        |> or_fail_with("Expected the A.4 vector")
      },
    ),
    it("makes a name-based UUID using MD5 from bytes that are not text", fn() {
      // Act
      let found =
        create_v3_from_bytes(namespace_dns, bytes) |> result.map(to_string)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal("a369863b-8183-344d-94bb-627175b23fb0")
      |> or_fail_with("Expected a369863b-8183-344d-94bb-627175b23fb0")
    }),
    it("makes a name-based UUID using SHA-1 from bytes that are not text", fn() {
      // Act
      let found =
        create_v5_from_bytes(namespace_dns, bytes) |> result.map(to_string)

      // Assert
      found
      |> should
      |> be_ok()
      |> be_equal("72407ae4-b3f3-5540-9eea-24279712bae7")
      |> or_fail_with("Expected 72407ae4-b3f3-5540-9eea-24279712bae7")
    }),
    it("refuses a name using MD5 that is not whole bytes (one bit short)", fn() {
      // Act
      let result = create_v3_from_bytes(namespace_dns, <<0:7>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(8, 7))
      |> or_fail_with("Expected SizeError(8, 7)")
    }),
    it(
      "refuses a name using SHA-1 that is not whole bytes (one bit short)",
      fn() {
        // Act
        let result = create_v5_from_bytes(namespace_dns, <<0:7>>)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(SizeError(8, 7))
        |> or_fail_with("Expected SizeError(8, 7)")
      },
    ),
    it("refuses a name using MD5 that is not whole bytes (one bit over)", fn() {
      // Act
      let result = create_v3_from_bytes(namespace_dns, <<0:9>>)

      // Assert
      result
      |> should
      |> be_error()
      |> be_equal(SizeError(16, 9))
      |> or_fail_with("Expected SizeError(16, 9)")
    }),
    it(
      "refuses a name using SHA-1 that is not whole bytes (one bit over)",
      fn() {
        // Act
        let result = create_v5_from_bytes(namespace_dns, <<0:9>>)

        // Assert
        result
        |> should
        |> be_error()
        |> be_equal(SizeError(16, 9))
        |> or_fail_with("Expected SizeError(16, 9)")
      },
    ),
  ]
}
