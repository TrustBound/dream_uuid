//// Execute the documented inputs and outputs on every run.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import snippets/api_build_v1.{check_build_v1}
import snippets/api_build_v4.{check_build_v4}
import snippets/api_build_v6.{check_build_v6}
import snippets/api_build_v7.{check_build_v7}
import snippets/api_compare.{check_compare}
import snippets/api_create_v1_at_clock.{check_create_v1_at_clock}
import snippets/api_create_v3_from_bytes.{check_create_v3_from_bytes}
import snippets/api_create_v5_from_bytes.{check_create_v5_from_bytes}
import snippets/api_create_v6_at_clock.{check_create_v6_at_clock}
import snippets/api_create_v7_at.{check_create_v7_at}
import snippets/api_create_v7_at_clock.{check_create_v7_at_clock}
import snippets/api_equal.{check_equal}
import snippets/api_field_error_to_error.{check_field_error_to_error}
import snippets/api_get_clock_sequence.{check_get_clock_sequence}
import snippets/api_get_unix_milliseconds.{check_get_unix_milliseconds}
import snippets/api_get_unix_seconds_and_nanoseconds.{
  check_get_unix_seconds_and_nanoseconds,
}
import snippets/api_is_max.{check_is_max}
import snippets/api_is_nil.{check_is_nil}
import snippets/api_md5.{check_md5}
import snippets/api_node.{check_node}
import snippets/api_parse_bytes.{check_parse_bytes}
import snippets/api_parse_error_to_error.{check_parse_error_to_error}
import snippets/api_parse_string.{check_parse_string}
import snippets/api_parse_urn.{check_parse_urn}
import snippets/api_sha1.{check_sha1}
import snippets/api_size_error_to_error.{check_size_error_to_error}
import snippets/api_to_bit_array.{check_to_bit_array}
import snippets/api_to_string.{check_to_string}
import snippets/api_to_urn_string.{check_to_urn_string}
import snippets/api_v1.{check_v1}
import snippets/api_v3.{check_v3}
import snippets/api_v4.{check_v4}
import snippets/api_v5.{check_v5}
import snippets/api_v6.{check_v6}
import snippets/api_v7.{check_v7}
import snippets/api_v8.{check_v8}
import snippets/api_variant.{check_variant}
import snippets/api_version.{check_version}

pub fn tests() -> TestSuite {
  describe("UUID reference examples", [
    it("checks the example for parse_bytes", fn() {
      // Act
      let actual = check_parse_bytes()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of parse_bytes")
    }),
    it("checks the example for to_bit_array", fn() {
      // Act
      let actual = check_to_bit_array()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of to_bit_array")
    }),
    it("checks the example for parse_string", fn() {
      // Act
      let actual = check_parse_string()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of parse_string")
    }),
    it("checks the example for to_string", fn() {
      // Act
      let actual = check_to_string()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of to_string")
    }),
    it("checks the example for parse_urn", fn() {
      // Act
      let actual = check_parse_urn()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of parse_urn")
    }),
    it("checks the example for to_urn_string", fn() {
      // Act
      let actual = check_to_urn_string()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of to_urn_string")
    }),
    it("checks the example for is_nil", fn() {
      // Act
      let actual = check_is_nil()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of is_nil")
    }),
    it("checks the example for is_max", fn() {
      // Act
      let actual = check_is_max()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of is_max")
    }),
    it("checks the example for version", fn() {
      // Act
      let actual = check_version()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of version")
    }),
    it("checks the example for variant", fn() {
      // Act
      let actual = check_variant()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of variant")
    }),
    it("checks the example for compare", fn() {
      // Act
      let actual = check_compare()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of compare")
    }),
    it("checks the example for equal", fn() {
      // Act
      let actual = check_equal()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of equal")
    }),
    it("checks the example for get_unix_milliseconds", fn() {
      // Act
      let actual = check_get_unix_milliseconds()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of get_unix_milliseconds")
    }),
    it("checks the example for get_unix_seconds_and_nanoseconds", fn() {
      // Act
      let actual = check_get_unix_seconds_and_nanoseconds()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with(
        "Expected the documented result of get_unix_seconds_and_nanoseconds",
      )
    }),
    it("checks the example for get_clock_sequence", fn() {
      // Act
      let actual = check_get_clock_sequence()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of get_clock_sequence")
    }),
    it("checks the example for node", fn() {
      // Act
      let actual = check_node()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of node")
    }),
    it("checks the example for build_v1", fn() {
      // Act
      let actual = check_build_v1()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of build_v1")
    }),
    it("checks the example for build_v6", fn() {
      // Act
      let actual = check_build_v6()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of build_v6")
    }),
    it("checks the example for build_v4", fn() {
      // Act
      let actual = check_build_v4()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of build_v4")
    }),
    it("checks the example for create_v7_at", fn() {
      // Act
      let actual = check_create_v7_at()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of create_v7_at")
    }),
    it("checks the example for build_v7", fn() {
      // Act
      let actual = check_build_v7()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of build_v7")
    }),
    it("checks the example for v8", fn() {
      // Act
      let actual = check_v8()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of v8")
    }),
    it("checks the example for parse_error_to_error", fn() {
      // Act
      let actual = check_parse_error_to_error()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of parse_error_to_error")
    }),
    it("checks the example for size_error_to_error", fn() {
      // Act
      let actual = check_size_error_to_error()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of size_error_to_error")
    }),
    it("checks the example for field_error_to_error", fn() {
      // Act
      let actual = check_field_error_to_error()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of field_error_to_error")
    }),
    it("checks the example for md5", fn() {
      // Act
      let actual = check_md5()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of md5")
    }),
    it("checks the example for sha1", fn() {
      // Act
      let actual = check_sha1()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of sha1")
    }),
    it("checks the example for v1", fn() {
      // Act
      let actual = check_v1()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of v1")
    }),
    it("checks the example for create_v1_at_clock", fn() {
      // Act
      let actual = check_create_v1_at_clock()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of create_v1_at_clock")
    }),
    it("checks the example for v4", fn() {
      // Act
      let actual = check_v4()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of v4")
    }),
    it("checks the example for v6", fn() {
      // Act
      let actual = check_v6()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of v6")
    }),
    it("checks the example for create_v6_at_clock", fn() {
      // Act
      let actual = check_create_v6_at_clock()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of create_v6_at_clock")
    }),
    it("checks the example for v7", fn() {
      // Act
      let actual = check_v7()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of v7")
    }),
    it("checks the example for create_v7_at_clock", fn() {
      // Act
      let actual = check_create_v7_at_clock()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of create_v7_at_clock")
    }),
    it("checks the example for v3", fn() {
      // Act
      let actual = check_v3()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of v3")
    }),
    it("checks the example for create_v3_from_bytes", fn() {
      // Act
      let actual = check_create_v3_from_bytes()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of create_v3_from_bytes")
    }),
    it("checks the example for v5", fn() {
      // Act
      let actual = check_v5()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of v5")
    }),
    it("checks the example for create_v5_from_bytes", fn() {
      // Act
      let actual = check_create_v5_from_bytes()

      // Assert
      actual
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the documented result of create_v5_from_bytes")
    }),
  ])
}
