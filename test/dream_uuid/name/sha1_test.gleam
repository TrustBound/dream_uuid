//// Check the portable SHA1 implementation used for name-based UUIDs.

import dream_test/matchers.{be_equal, have_length, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, it}
import dream_uuid/name/sha1.{sha1}
import fixtures/bytes_of_each_length.{bytes_of_each_length}
import gleam/bit_array.{base16_encode}
import gleam/list.{repeat}
import gleam/string.{concat, lowercase}
import matchers/match_erlang_sha1.{match_erlang_sha1}

pub fn tests() -> TestSuite {
  describe("hashing names with SHA1", sha1_tests())
}

/// The vectors of FIPS 180 and RFC 3174, and 1,000 bytes of "a".
fn sha1_tests() -> List(UnitNode) {
  [
    it("hashes an empty name", fn() {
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
    it("hashes a name of three letters", fn() {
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
    it("hashes a name of 56 characters", fn() {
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
    }),
    it("hashes a name of 1000 characters", fn() {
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
    }),
    it("hashes names of every length from 0 to 200 bytes as Erlang does", fn() {
      // Act
      let inputs = bytes_of_each_length()

      // Assert
      inputs
      |> should
      |> have_length(201)
      |> match_erlang_sha1()
      |> or_fail_with("Expected the SHA-1 digest of Erlang")
    }),
  ]
}
