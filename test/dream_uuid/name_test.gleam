//// Name-based UUIDs (v3 and v5), the four namespaces, and the MD5 and
//// SHA-1 code in pure Gleam that the JavaScript target uses.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  type SizeError, type Uuid, SizeError, namespace_dns, namespace_oid,
  namespace_url, namespace_x500, v3, v3_bytes, v5, v5_bytes,
}
import dream_uuid/internal/md5.{md5}
import dream_uuid/internal/sha1.{sha1}
import gleam/bit_array.{base16_encode, bit_size}
import gleam/int.{range}
import gleam/list.{append, count, repeat}
import gleam/result
import gleam/string.{concat, inspect, length, lowercase}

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
  list.map(
    [
      #("DNS", namespace_dns, "6ba7b810-9dad-11d1-80b4-00c04fd430c8"),
      #("URL", namespace_url, "6ba7b811-9dad-11d1-80b4-00c04fd430c8"),
      #("OID", namespace_oid, "6ba7b812-9dad-11d1-80b4-00c04fd430c8"),
      #("X.500", namespace_x500, "6ba7b814-9dad-11d1-80b4-00c04fd430c8"),
    ],
    fn(example) {
      let #(name, namespace, expected) = example
      it("the " <> name <> " namespace is " <> expected, fn() {
        // Act
        let text = dream_uuid.to_string(namespace)

        // Assert
        text
        |> should
        |> be_equal(expected)
        |> or_fail_with("Expected " <> expected)
      })
    },
  )
}

/// The expected values come from Python's `uuid.uuid3` and `uuid.uuid5`.
fn name_tests() -> List(UnitNode) {
  [
    #(
      "v3",
      v3,
      "URL",
      namespace_url,
      "https://www.example.com/",
      "7fed185f-0864-319f-875b-a3d5458e30ac",
    ),
    #(
      "v5",
      v5,
      "URL",
      namespace_url,
      "https://www.example.com/",
      "3d3ed9d2-aa3d-5fa6-90e8-ed662e90f559",
    ),
    #(
      "v3",
      v3,
      "OID",
      namespace_oid,
      "1.3.6.1",
      "dd1a1cef-13d5-368a-ad82-eca71acd4cd1",
    ),
    #(
      "v5",
      v5,
      "OID",
      namespace_oid,
      "1.3.6.1",
      "1447fa61-5277-5fef-a9b3-fbc6e44f4af3",
    ),
    #(
      "v3",
      v3,
      "X.500",
      namespace_x500,
      "cn=John Doe, o=Example, c=US",
      "b74298f0-a1bb-37ce-9e86-6495c204ba7f",
    ),
    #(
      "v5",
      v5,
      "X.500",
      namespace_x500,
      "cn=John Doe, o=Example, c=US",
      "d9f51aaa-053a-560c-8caa-603d691b2506",
    ),
    #(
      "v3",
      v3,
      "DNS",
      namespace_dns,
      "",
      "c87ee674-4ddc-3efe-a74e-dfe25da5d7b3",
    ),
    #(
      "v5",
      v5,
      "DNS",
      namespace_dns,
      "",
      "4ebd0208-8328-5d69-8c44-ec50939c0967",
    ),
    #(
      "v3",
      v3,
      "DNS",
      namespace_dns,
      "ü日本",
      "94d498d4-9acf-3470-b866-4959f781c79c",
    ),
    #(
      "v5",
      v5,
      "DNS",
      namespace_dns,
      "ü日本",
      "cb971737-bd27-5d7d-8810-7764487d03f1",
    ),
  ]
  |> list.map(fn(example) {
    let #(version, make, namespace_name, namespace, name, expected) = example
    it(
      version
        <> " of "
        <> inspect(name)
        <> " in "
        <> namespace_name
        <> " is "
        <> expected,
      fn() {
        // Act
        let text = dream_uuid.to_string(make(namespace, name))

        // Assert
        text
        |> should
        |> be_equal(expected)
        |> or_fail_with("Expected " <> expected)
      },
    )
  })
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
    size_test("v3_bytes", v3_bytes, <<0:7>>, SizeError(8, 7)),
    size_test("v5_bytes", v5_bytes, <<0:7>>, SizeError(8, 7)),
    size_test("v3_bytes", v3_bytes, <<0:9>>, SizeError(16, 9)),
    size_test("v5_bytes", v5_bytes, <<0:9>>, SizeError(16, 9)),
  ]
}

fn size_test(
  name: String,
  make: fn(Uuid, BitArray) -> Result(Uuid, SizeError),
  bits: BitArray,
  expected: SizeError,
) -> UnitNode {
  it(name <> " refuses " <> int.to_string(bit_size(bits)) <> " bits", fn() {
    // Act
    let result = make(namespace_dns, bits)

    // Assert
    result
    |> should
    |> be_equal(Error(expected))
    |> or_fail_with("Expected " <> inspect(expected))
  })
}

/// The test suite of RFC 1321 section A.5, and 1,000 bytes of "a".
fn md5_tests() -> List(UnitNode) {
  [
    #("", "d41d8cd98f00b204e9800998ecf8427e"),
    #("a", "0cc175b9c0f1b6a831c399e269772661"),
    #("abc", "900150983cd24fb0d6963f7d28e17f72"),
    #("message digest", "f96b697d7cb7938d525a2f31aaf161d0"),
    #("abcdefghijklmnopqrstuvwxyz", "c3fcd3d76192e4007dfb496cca67e13b"),
    #(
      "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789",
      "d174ab98d277d9f5a5611c2c9f419d9f",
    ),
    #(concat(repeat("1234567890", 8)), "57edf4a22be3c955ac49da2e2107b67a"),
    #(concat(repeat("a", 1000)), "cabe45dcc9ae5b66ba86600cca6b8ba8"),
  ]
  |> list.map(fn(example) {
    let #(text, expected) = example
    it("MD5 of " <> short(text) <> " is " <> expected, fn() {
      // Act
      let #(a, b, c, d) = md5(<<text:utf8>>)

      // Assert
      lowercase(base16_encode(<<a:32, b:32, c:32, d:32>>))
      |> should
      |> be_equal(expected)
      |> or_fail_with("Expected " <> expected)
    })
  })
  |> append([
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
  ])
}

/// The vectors of FIPS 180 and RFC 3174, and 1,000 bytes of "a".
fn sha1_tests() -> List(UnitNode) {
  [
    #("", "da39a3ee5e6b4b0d3255bfef95601890afd80709"),
    #("abc", "a9993e364706816aba3e25717850c26c9cd0d89d"),
    #(
      "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq",
      "84983e441c3bd26ebaae4aa1f95129e5e54670f1",
    ),
    #(concat(repeat("a", 1000)), "291e9a6c66994949b57ba5e650361e98fc36b1ba"),
  ]
  |> list.map(fn(example) {
    let #(text, expected) = example
    it("SHA-1 of " <> short(text) <> " is " <> expected, fn() {
      // Act
      let #(a, b, c, d, e) = sha1(<<text:utf8>>)

      // Assert
      lowercase(base16_encode(<<a:32, b:32, c:32, d:32, e:32>>))
      |> should
      |> be_equal(expected)
      |> or_fail_with("Expected " <> expected)
    })
  })
  |> append([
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
  ])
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

fn short(text: String) -> String {
  case length(text) > 20 {
    True -> int.to_string(length(text)) <> " characters"
    False -> inspect(text)
  }
}

@external(erlang, "dream_uuid_test_ffi", "erlang_md5")
fn erlang_md5(data: BitArray) -> BitArray

@external(erlang, "dream_uuid_test_ffi", "erlang_sha1")
fn erlang_sha1(data: BitArray) -> BitArray
