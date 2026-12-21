//// Check the portable MD5 implementation used for name-based UUIDs.

import dream_test/matchers.{be_equal, have_length, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, it}
import dream_uuid/name/md5.{md5}
import fixtures/bytes_of_each_length.{bytes_of_each_length}
import gleam/bit_array.{base16_encode}
import gleam/list.{repeat}
import gleam/string.{concat, lowercase}
import matchers/match_erlang_md5.{match_erlang_md5}

pub fn tests() -> TestSuite {
  describe("hashing names with MD5", md5_tests())
}

/// The test suite of RFC 1321 section A.5, and 1,000 bytes of "a".
fn md5_tests() -> List(UnitNode) {
  [
    it("hashes an empty name", fn() {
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
    it("hashes a name of one letter", fn() {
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
    it("hashes a name of three letters", fn() {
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
    it("hashes a two-word name", fn() {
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
    it("hashes a name of 26 characters", fn() {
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
    it("hashes a name of 62 characters", fn() {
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
    it("hashes a name of 80 characters", fn() {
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
    it("hashes a name of 1000 characters", fn() {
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
    it("hashes names of every length from 0 to 200 bytes as Erlang does", fn() {
      // Act
      let inputs = bytes_of_each_length()

      // Assert
      inputs
      |> should
      |> have_length(201)
      |> match_erlang_md5()
      |> or_fail_with("Expected the MD5 digest of Erlang")
    }),
  ]
}
