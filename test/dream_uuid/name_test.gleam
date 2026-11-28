//// Name-based UUIDs (v3 and v5), the four namespaces, and the MD5 and
//// SHA-1 code in pure Gleam that the JavaScript target uses.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  SizeError, namespace_dns, namespace_oid, namespace_url, namespace_x500, v3,
  v3_bytes, v5, v5_bytes,
}
import dream_uuid/internal/md5.{md5}
import dream_uuid/internal/sha1.{sha1}
import gleam/bit_array.{base16_encode}
import gleam/int.{range}
import gleam/list.{count, repeat}
import gleam/result
import gleam/string.{concat, lowercase}

pub fn tests() -> TestSuite {
  describe("name-based UUIDs", [
    group("namespaces", namespace_tests()),
    group("v3 and v5", name_tests()),
    group("names that are bytes", bytes_tests()),
    group("MD5 in pure Gleam", md5_tests()),
    group("SHA-1 in pure Gleam", sha1_tests()),
  ])
}

fn namespace_tests() -> List(UnitNode) {
  [
    it("the DNS namespace is 6ba7b810-9dad-11d1-80b4-00c04fd430c8", fn() {
      // Act
      let text = dream_uuid.to_string(namespace_dns)

      // Assert
      text
      |> should
      |> be_equal("6ba7b810-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected 6ba7b810-9dad-11d1-80b4-00c04fd430c8")
    }),
    it("the URL namespace is 6ba7b811-9dad-11d1-80b4-00c04fd430c8", fn() {
      // Act
      let text = dream_uuid.to_string(namespace_url)

      // Assert
      text
      |> should
      |> be_equal("6ba7b811-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected 6ba7b811-9dad-11d1-80b4-00c04fd430c8")
    }),
    it("the OID namespace is 6ba7b812-9dad-11d1-80b4-00c04fd430c8", fn() {
      // Act
      let text = dream_uuid.to_string(namespace_oid)

      // Assert
      text
      |> should
      |> be_equal("6ba7b812-9dad-11d1-80b4-00c04fd430c8")
      |> or_fail_with("Expected 6ba7b812-9dad-11d1-80b4-00c04fd430c8")
    }),
    it("the X.500 namespace is 6ba7b814-9dad-11d1-80b4-00c04fd430c8", fn() {
      // Act
      let text = dream_uuid.to_string(namespace_x500)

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
    it(
      "v3 of \"https://www.example.com/\" in URL is 7fed185f-0864-319f-875b-a3d5458e30ac",
      fn() {
        // Act
        let text =
          dream_uuid.to_string(v3(namespace_url, "https://www.example.com/"))

        // Assert
        text
        |> should
        |> be_equal("7fed185f-0864-319f-875b-a3d5458e30ac")
        |> or_fail_with("Expected 7fed185f-0864-319f-875b-a3d5458e30ac")
      },
    ),
    it(
      "v5 of \"https://www.example.com/\" in URL is 3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559",
      fn() {
        // Act
        let text =
          dream_uuid.to_string(v5(namespace_url, "https://www.example.com/"))

        // Assert
        text
        |> should
        |> be_equal("3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559")
        |> or_fail_with("Expected 3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559")
      },
    ),
    it("v3 of \"1.3.6.1\" in OID is dd1a1cef-13d5-368a-ad82-eca71acd4cd1", fn() {
      // Act
      let text = dream_uuid.to_string(v3(namespace_oid, "1.3.6.1"))

      // Assert
      text
      |> should
      |> be_equal("dd1a1cef-13d5-368a-ad82-eca71acd4cd1")
      |> or_fail_with("Expected dd1a1cef-13d5-368a-ad82-eca71acd4cd1")
    }),
    it("v5 of \"1.3.6.1\" in OID is 1447fa61-5277-5fef-a9b3-fbc6e44f4af3", fn() {
      // Act
      let text = dream_uuid.to_string(v5(namespace_oid, "1.3.6.1"))

      // Assert
      text
      |> should
      |> be_equal("1447fa61-5277-5fef-a9b3-fbc6e44f4af3")
      |> or_fail_with("Expected 1447fa61-5277-5fef-a9b3-fbc6e44f4af3")
    }),
    it(
      "v3 of \"cn=John Doe, o=Example, c=US\" in X.500 is b74298f0-a1bb-37ce-9e86-6495c204ba7f",
      fn() {
        // Act
        let text =
          dream_uuid.to_string(v3(
            namespace_x500,
            "cn=John Doe, o=Example, c=US",
          ))

        // Assert
        text
        |> should
        |> be_equal("b74298f0-a1bb-37ce-9e86-6495c204ba7f")
        |> or_fail_with("Expected b74298f0-a1bb-37ce-9e86-6495c204ba7f")
      },
    ),
    it(
      "v5 of \"cn=John Doe, o=Example, c=US\" in X.500 is d9f51aaa-053a-560c-8caa-603d691b2506",
      fn() {
        // Act
        let text =
          dream_uuid.to_string(v5(
            namespace_x500,
            "cn=John Doe, o=Example, c=US",
          ))

        // Assert
        text
        |> should
        |> be_equal("d9f51aaa-053a-560c-8caa-603d691b2506")
        |> or_fail_with("Expected d9f51aaa-053a-560c-8caa-603d691b2506")
      },
    ),
    it("v3 of \"\" in DNS is c87ee674-4ddc-3efe-a74e-dfe25da5d7b3", fn() {
      // Act
      let text = dream_uuid.to_string(v3(namespace_dns, ""))

      // Assert
      text
      |> should
      |> be_equal("c87ee674-4ddc-3efe-a74e-dfe25da5d7b3")
      |> or_fail_with("Expected c87ee674-4ddc-3efe-a74e-dfe25da5d7b3")
    }),
    it("v5 of \"\" in DNS is 4ebd0208-8328-5d69-8c44-ec50939c0967", fn() {
      // Act
      let text = dream_uuid.to_string(v5(namespace_dns, ""))

      // Assert
      text
      |> should
      |> be_equal("4ebd0208-8328-5d69-8c44-ec50939c0967")
      |> or_fail_with("Expected 4ebd0208-8328-5d69-8c44-ec50939c0967")
    }),
    it("v3 of \"ü日本\" in DNS is 94d498d4-9acf-3470-b866-4959f781c79c", fn() {
      // Act
      let text = dream_uuid.to_string(v3(namespace_dns, "ü日本"))

      // Assert
      text
      |> should
      |> be_equal("94d498d4-9acf-3470-b866-4959f781c79c")
      |> or_fail_with("Expected 94d498d4-9acf-3470-b866-4959f781c79c")
    }),
    it("v5 of \"ü日本\" in DNS is cb971737-bd27-5d7d-8810-7764487d03f1", fn() {
      // Act
      let text = dream_uuid.to_string(v5(namespace_dns, "ü日本"))

      // Assert
      text
      |> should
      |> be_equal("cb971737-bd27-5d7d-8810-7764487d03f1")
      |> or_fail_with("Expected cb971737-bd27-5d7d-8810-7764487d03f1")
    }),
  ]
}

fn bytes_tests() -> List(UnitNode) {
  let bytes = <<0xff, 0x00, 0x80>>
  [
    it("v3_bytes of text bytes is v3 of the text", fn() {
      // Act
      let found = v3_bytes(namespace_dns, <<"www.example.com":utf8>>)

      // Assert
      found
      |> should
      |> be_equal(Ok(v3(namespace_dns, "www.example.com")))
      |> or_fail_with("Expected the A.2 vector")
    }),
    it("v5_bytes of text bytes is v5 of the text", fn() {
      // Act
      let found = v5_bytes(namespace_dns, <<"www.example.com":utf8>>)

      // Assert
      found
      |> should
      |> be_equal(Ok(v5(namespace_dns, "www.example.com")))
      |> or_fail_with("Expected the A.4 vector")
    }),
    it("v3_bytes takes bytes that are not UTF-8", fn() {
      // Act
      let found =
        v3_bytes(namespace_dns, bytes) |> result.map(dream_uuid.to_string)

      // Assert
      found
      |> should
      |> be_equal(Ok("a369863b-8183-344d-94bb-627175b23fb0"))
      |> or_fail_with("Expected a369863b-8183-344d-94bb-627175b23fb0")
    }),
    it("v5_bytes takes bytes that are not UTF-8", fn() {
      // Act
      let found =
        v5_bytes(namespace_dns, bytes) |> result.map(dream_uuid.to_string)

      // Assert
      found
      |> should
      |> be_equal(Ok("72407ae4-b3f3-5540-9eea-24279712bae7"))
      |> or_fail_with("Expected 72407ae4-b3f3-5540-9eea-24279712bae7")
    }),
    it("v3_bytes refuses 7 bits", fn() {
      // Act
      let result = v3_bytes(namespace_dns, <<0:7>>)

      // Assert
      result
      |> should
      |> be_equal(Error(SizeError(8, 7)))
      |> or_fail_with("Expected SizeError(8, 7)")
    }),
    it("v5_bytes refuses 7 bits", fn() {
      // Act
      let result = v5_bytes(namespace_dns, <<0:7>>)

      // Assert
      result
      |> should
      |> be_equal(Error(SizeError(8, 7)))
      |> or_fail_with("Expected SizeError(8, 7)")
    }),
    it("v3_bytes refuses 9 bits", fn() {
      // Act
      let result = v3_bytes(namespace_dns, <<0:9>>)

      // Assert
      result
      |> should
      |> be_equal(Error(SizeError(16, 9)))
      |> or_fail_with("Expected SizeError(16, 9)")
    }),
    it("v5_bytes refuses 9 bits", fn() {
      // Act
      let result = v5_bytes(namespace_dns, <<0:9>>)

      // Assert
      result
      |> should
      |> be_equal(Error(SizeError(16, 9)))
      |> or_fail_with("Expected SizeError(16, 9)")
    }),
  ]
}

/// The test suite of RFC 1321 section A.5, and 1,000 bytes of "a".
fn md5_tests() -> List(UnitNode) {
  [
    it("MD5 of \"\" is d41d8cd98f00b204e9800998ecf8427e", fn() {
      // Arrange
      let text = ""
      let #(a, b, c, d) = md5(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32>>))

      // Assert
      digest
      |> should
      |> be_equal("d41d8cd98f00b204e9800998ecf8427e")
      |> or_fail_with("Expected d41d8cd98f00b204e9800998ecf8427e")
    }),
    it("MD5 of \"a\" is 0cc175b9c0f1b6a831c399e269772661", fn() {
      // Arrange
      let text = "a"
      let #(a, b, c, d) = md5(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32>>))

      // Assert
      digest
      |> should
      |> be_equal("0cc175b9c0f1b6a831c399e269772661")
      |> or_fail_with("Expected 0cc175b9c0f1b6a831c399e269772661")
    }),
    it("MD5 of \"abc\" is 900150983cd24fb0d6963f7d28e17f72", fn() {
      // Arrange
      let text = "abc"
      let #(a, b, c, d) = md5(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32>>))

      // Assert
      digest
      |> should
      |> be_equal("900150983cd24fb0d6963f7d28e17f72")
      |> or_fail_with("Expected 900150983cd24fb0d6963f7d28e17f72")
    }),
    it("MD5 of \"message digest\" is f96b697d7cb7938d525a2f31aaf161d0", fn() {
      // Arrange
      let text = "message digest"
      let #(a, b, c, d) = md5(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32>>))

      // Assert
      digest
      |> should
      |> be_equal("f96b697d7cb7938d525a2f31aaf161d0")
      |> or_fail_with("Expected f96b697d7cb7938d525a2f31aaf161d0")
    }),
    it("MD5 of 26 characters is c3fcd3d76192e4007dfb496cca67e13b", fn() {
      // Arrange
      let text = "abcdefghijklmnopqrstuvwxyz"
      let #(a, b, c, d) = md5(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32>>))

      // Assert
      digest
      |> should
      |> be_equal("c3fcd3d76192e4007dfb496cca67e13b")
      |> or_fail_with("Expected c3fcd3d76192e4007dfb496cca67e13b")
    }),
    it("MD5 of 62 characters is d174ab98d277d9f5a5611c2c9f419d9f", fn() {
      // Arrange
      let text =
        "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
      let #(a, b, c, d) = md5(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32>>))

      // Assert
      digest
      |> should
      |> be_equal("d174ab98d277d9f5a5611c2c9f419d9f")
      |> or_fail_with("Expected d174ab98d277d9f5a5611c2c9f419d9f")
    }),
    it("MD5 of 80 characters is 57edf4a22be3c955ac49da2e2107b67a", fn() {
      // Arrange
      let text = concat(repeat("1234567890", 8))
      let #(a, b, c, d) = md5(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32>>))

      // Assert
      digest
      |> should
      |> be_equal("57edf4a22be3c955ac49da2e2107b67a")
      |> or_fail_with("Expected 57edf4a22be3c955ac49da2e2107b67a")
    }),
    it("MD5 of 1000 characters is cabe45dcc9ae5b66ba86600cca6b8ba8", fn() {
      // Arrange
      let text = concat(repeat("a", 1000))
      let #(a, b, c, d) = md5(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32>>))

      // Assert
      digest
      |> should
      |> be_equal("cabe45dcc9ae5b66ba86600cca6b8ba8")
      |> or_fail_with("Expected cabe45dcc9ae5b66ba86600cca6b8ba8")
    }),
    it("MD5 agrees with Erlang for each length from 0 to 200 bytes", fn() {
      // Arrange
      let inputs = lengths()

      // Act
      let wrong =
        count(inputs, fn(data) {
          let #(a, b, c, d) = md5(data)
          <<a:32, b:32, c:32, d:32>> != erlang_md5(data)
        })

      // Assert
      wrong |> should |> be_equal(0) |> or_fail_with("Expected 0 wrong digests")
    }),
  ]
}

/// The vectors of FIPS 180 and RFC 3174, and 1,000 bytes of "a".
fn sha1_tests() -> List(UnitNode) {
  [
    it("SHA-1 of \"\" is da39a3ee5e6b4b0d3255bfef95601890afd80709", fn() {
      // Arrange
      let text = ""
      let #(a, b, c, d, e) = sha1(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32, e:32>>))

      // Assert
      digest
      |> should
      |> be_equal("da39a3ee5e6b4b0d3255bfef95601890afd80709")
      |> or_fail_with("Expected da39a3ee5e6b4b0d3255bfef95601890afd80709")
    }),
    it("SHA-1 of \"abc\" is a9993e364706816aba3e25717850c26c9cd0d89d", fn() {
      // Arrange
      let text = "abc"
      let #(a, b, c, d, e) = sha1(<<text:utf8>>)

      // Act
      let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32, e:32>>))

      // Assert
      digest
      |> should
      |> be_equal("a9993e364706816aba3e25717850c26c9cd0d89d")
      |> or_fail_with("Expected a9993e364706816aba3e25717850c26c9cd0d89d")
    }),
    it(
      "SHA-1 of 56 characters is 84983e441c3bd26ebaae4aa1f95129e5e54670f1",
      fn() {
        // Arrange
        let text = "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"
        let #(a, b, c, d, e) = sha1(<<text:utf8>>)

        // Act
        let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32, e:32>>))

        // Assert
        digest
        |> should
        |> be_equal("84983e441c3bd26ebaae4aa1f95129e5e54670f1")
        |> or_fail_with("Expected 84983e441c3bd26ebaae4aa1f95129e5e54670f1")
      },
    ),
    it(
      "SHA-1 of 1000 characters is 291e9a6c66994949b57ba5e650361e98fc36b1ba",
      fn() {
        // Arrange
        let text = concat(repeat("a", 1000))
        let #(a, b, c, d, e) = sha1(<<text:utf8>>)

        // Act
        let digest = lowercase(base16_encode(<<a:32, b:32, c:32, d:32, e:32>>))

        // Assert
        digest
        |> should
        |> be_equal("291e9a6c66994949b57ba5e650361e98fc36b1ba")
        |> or_fail_with("Expected 291e9a6c66994949b57ba5e650361e98fc36b1ba")
      },
    ),
    it("SHA-1 agrees with Erlang for each length from 0 to 200 bytes", fn() {
      // Arrange
      let inputs = lengths()

      // Act
      let wrong =
        count(inputs, fn(data) {
          let #(a, b, c, d, e) = sha1(data)
          <<a:32, b:32, c:32, d:32, e:32>> != erlang_sha1(data)
        })

      // Assert
      wrong |> should |> be_equal(0) |> or_fail_with("Expected 0 wrong digests")
    }),
  ]
}

/// One input for each length from 0 to 200 bytes. Each byte is different
/// from its neighbours, so a byte in the wrong place changes the digest.
fn lengths() -> List(BitArray) {
  range(from: 200, to: -1, with: [], run: fn(found, size) {
    [bytes_of(size), ..found]
  })
}

fn bytes_of(size: Int) -> BitArray {
  range(from: 0, to: size, with: <<>>, run: fn(bits, index) {
    <<bits:bits, { { index * 7 + size } % 256 }>>
  })
}

@external(erlang, "dream_uuid_test_ffi", "erlang_md5")
fn erlang_md5(data: BitArray) -> BitArray

@external(erlang, "dream_uuid_test_ffi", "erlang_sha1")
fn erlang_sha1(data: BitArray) -> BitArray
