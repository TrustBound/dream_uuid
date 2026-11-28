//// The test vectors of RFC 9562 Appendix A and Appendix B, and the nil and
//// max UUIDs of sections 5.9 and 5.10.

import dream_test/matchers.{be_equal, be_ok, be_some, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  Future, Ncs, Rfc, Unknown, V1, V3, V4, V5, V6, V7, V8, clock_sequence,
  from_bit_array, from_string, max, namespace_dns, nil, node, to_bit_array,
  to_string, unix_milliseconds, v1_from, v3, v4_from, v5, v6_from, v7_from, v8,
  variant, version,
}
import gleam/result.{unwrap}

/// The 60-bit timestamp, clock sequence and node of A.1 and A.5.
const timestamp = <<0x1EC9414:28, 0xC232AB00:32>>

const a1_clock_sequence = 0x33C8

const a1_node = 0x9F6BDECED846

pub fn tests() -> TestSuite {
  describe("the examples in RFC 9562", vector_tests())
}

fn vector_tests() -> List(UnitNode) {
  [
    group("the version 1 example in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid = unwrap(v1_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("c232ab00-9414-11ec-b3c8-9f6bdeced846")
        |> or_fail_with("Expected c232ab00-9414-11ec-b3c8-9f6bdeced846")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid = unwrap(v1_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let parsed = from_string("c232ab00-9414-11ec-b3c8-9f6bdeced846")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of c232ab00-9414-11ec-b3c8-9f6bdeced846",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid = unwrap(v1_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of c232ab00-9414-11ec-b3c8-9f6bdeced846",
        )
      }),
      it("reports version 1", fn() {
        // Arrange
        let uuid = unwrap(v1_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V1)
        |> or_fail_with("Expected V1")
      }),
      it("uses the standard layout", fn() {
        // Arrange
        let uuid = unwrap(v1_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
      it("has the time the standard gives", fn() {
        // Arrange
        let uuid = unwrap(v1_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(1_645_557_742_000)
        |> or_fail_with("Expected Some(1645557742000)")
      }),
      it("gives back the clock sequence it was made with", fn() {
        // Arrange
        let uuid = unwrap(v1_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(a1_clock_sequence)
        |> or_fail_with("Expected Some(0x33C8)")
      }),
      it("gives back the node it was made with", fn() {
        // Arrange
        let uuid = unwrap(v1_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(a1_node)
        |> or_fail_with("Expected Some(0x9F6BDECED846)")
      }),
    ]),
    group("the name-based example using MD5 in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid = v3(namespace_dns, "www.example.com")

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("5df41881-3aed-3515-88a7-2f4a814cf09e")
        |> or_fail_with("Expected 5df41881-3aed-3515-88a7-2f4a814cf09e")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid = v3(namespace_dns, "www.example.com")

        // Act
        let parsed = from_string("5df41881-3aed-3515-88a7-2f4a814cf09e")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 5df41881-3aed-3515-88a7-2f4a814cf09e",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid = v3(namespace_dns, "www.example.com")

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 5df41881-3aed-3515-88a7-2f4a814cf09e",
        )
      }),
      it("reports version 3", fn() {
        // Arrange
        let uuid = v3(namespace_dns, "www.example.com")

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V3)
        |> or_fail_with("Expected V3")
      }),
      it("uses the standard layout", fn() {
        // Arrange
        let uuid = v3(namespace_dns, "www.example.com")

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
    ]),
    group("the random example in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid =
          unwrap(
            v4_from(<<
              0x919108f7:32,
              0x52d13320:32,
              0x5bacf847:32,
              0xdb4148a8:32,
            >>),
            nil,
          )

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("919108f7-52d1-4320-9bac-f847db4148a8")
        |> or_fail_with("Expected 919108f7-52d1-4320-9bac-f847db4148a8")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid =
          unwrap(
            v4_from(<<
              0x919108f7:32,
              0x52d13320:32,
              0x5bacf847:32,
              0xdb4148a8:32,
            >>),
            nil,
          )

        // Act
        let parsed = from_string("919108f7-52d1-4320-9bac-f847db4148a8")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 919108f7-52d1-4320-9bac-f847db4148a8",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid =
          unwrap(
            v4_from(<<
              0x919108f7:32,
              0x52d13320:32,
              0x5bacf847:32,
              0xdb4148a8:32,
            >>),
            nil,
          )

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 919108f7-52d1-4320-9bac-f847db4148a8",
        )
      }),
      it("reports version 4", fn() {
        // Arrange
        let uuid =
          unwrap(
            v4_from(<<
              0x919108f7:32,
              0x52d13320:32,
              0x5bacf847:32,
              0xdb4148a8:32,
            >>),
            nil,
          )

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V4)
        |> or_fail_with("Expected V4")
      }),
      it("uses the standard layout", fn() {
        // Arrange
        let uuid =
          unwrap(
            v4_from(<<
              0x919108f7:32,
              0x52d13320:32,
              0x5bacf847:32,
              0xdb4148a8:32,
            >>),
            nil,
          )

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
    ]),
    group("the name-based example using SHA-1 in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid = v5(namespace_dns, "www.example.com")

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("2ed6657d-e927-568b-95e1-2665a8aea6a2")
        |> or_fail_with("Expected 2ed6657d-e927-568b-95e1-2665a8aea6a2")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid = v5(namespace_dns, "www.example.com")

        // Act
        let parsed = from_string("2ed6657d-e927-568b-95e1-2665a8aea6a2")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 2ed6657d-e927-568b-95e1-2665a8aea6a2",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid = v5(namespace_dns, "www.example.com")

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 2ed6657d-e927-568b-95e1-2665a8aea6a2",
        )
      }),
      it("reports version 5", fn() {
        // Arrange
        let uuid = v5(namespace_dns, "www.example.com")

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V5)
        |> or_fail_with("Expected V5")
      }),
      it("uses the standard layout", fn() {
        // Arrange
        let uuid = v5(namespace_dns, "www.example.com")

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
    ]),
    group("the version 6 example in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid = unwrap(v6_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("1ec9414c-232a-6b00-b3c8-9f6bdeced846")
        |> or_fail_with("Expected 1ec9414c-232a-6b00-b3c8-9f6bdeced846")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid = unwrap(v6_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let parsed = from_string("1ec9414c-232a-6b00-b3c8-9f6bdeced846")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 1ec9414c-232a-6b00-b3c8-9f6bdeced846",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid = unwrap(v6_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 1ec9414c-232a-6b00-b3c8-9f6bdeced846",
        )
      }),
      it("reports version 6", fn() {
        // Arrange
        let uuid = unwrap(v6_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V6)
        |> or_fail_with("Expected V6")
      }),
      it("uses the standard layout", fn() {
        // Arrange
        let uuid = unwrap(v6_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
      it("has the time the standard gives", fn() {
        // Arrange
        let uuid = unwrap(v6_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(1_645_557_742_000)
        |> or_fail_with("Expected Some(1645557742000)")
      }),
      it("gives back the clock sequence it was made with", fn() {
        // Arrange
        let uuid = unwrap(v6_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = clock_sequence(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(a1_clock_sequence)
        |> or_fail_with("Expected Some(0x33C8)")
      }),
      it("gives back the node it was made with", fn() {
        // Arrange
        let uuid = unwrap(v6_from(timestamp, a1_clock_sequence, a1_node), nil)

        // Act
        let found = node(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(a1_node)
        |> or_fail_with("Expected Some(0x9F6BDECED846)")
      }),
    ]),
    group("the time-ordered example in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid =
          unwrap(
            v7_from(0x017F22E279B0, 0xCC3, <<0x18C4DC0C:30, 0x0C07398F:32>>),
            nil,
          )

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("017f22e2-79b0-7cc3-98c4-dc0c0c07398f")
        |> or_fail_with("Expected 017f22e2-79b0-7cc3-98c4-dc0c0c07398f")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid =
          unwrap(
            v7_from(0x017F22E279B0, 0xCC3, <<0x18C4DC0C:30, 0x0C07398F:32>>),
            nil,
          )

        // Act
        let parsed = from_string("017f22e2-79b0-7cc3-98c4-dc0c0c07398f")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 017f22e2-79b0-7cc3-98c4-dc0c0c07398f",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid =
          unwrap(
            v7_from(0x017F22E279B0, 0xCC3, <<0x18C4DC0C:30, 0x0C07398F:32>>),
            nil,
          )

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 017f22e2-79b0-7cc3-98c4-dc0c0c07398f",
        )
      }),
      it("reports version 7", fn() {
        // Arrange
        let uuid =
          unwrap(
            v7_from(0x017F22E279B0, 0xCC3, <<0x18C4DC0C:30, 0x0C07398F:32>>),
            nil,
          )

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V7)
        |> or_fail_with("Expected V7")
      }),
      it("uses the standard layout", fn() {
        // Arrange
        let uuid =
          unwrap(
            v7_from(0x017F22E279B0, 0xCC3, <<0x18C4DC0C:30, 0x0C07398F:32>>),
            nil,
          )

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
      it("has the time the standard gives", fn() {
        // Arrange
        let uuid =
          unwrap(
            v7_from(0x017F22E279B0, 0xCC3, <<0x18C4DC0C:30, 0x0C07398F:32>>),
            nil,
          )

        // Act
        let found = unix_milliseconds(uuid)

        // Assert
        found
        |> should
        |> be_some()
        |> be_equal(1_645_557_742_000)
        |> or_fail_with("Expected Some(1645557742000)")
      }),
    ]),
    group("the first custom example in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x2489E9AD:32, 0x2EE20E00:32, 0x0EC932D5:32, 0xF69181C0:32>>),
            nil,
          )

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("2489e9ad-2ee2-8e00-8ec9-32d5f69181c0")
        |> or_fail_with("Expected 2489e9ad-2ee2-8e00-8ec9-32d5f69181c0")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x2489E9AD:32, 0x2EE20E00:32, 0x0EC932D5:32, 0xF69181C0:32>>),
            nil,
          )

        // Act
        let parsed = from_string("2489e9ad-2ee2-8e00-8ec9-32d5f69181c0")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 2489e9ad-2ee2-8e00-8ec9-32d5f69181c0",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x2489E9AD:32, 0x2EE20E00:32, 0x0EC932D5:32, 0xF69181C0:32>>),
            nil,
          )

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 2489e9ad-2ee2-8e00-8ec9-32d5f69181c0",
        )
      }),
      it("reports version 8", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x2489E9AD:32, 0x2EE20E00:32, 0x0EC932D5:32, 0xF69181C0:32>>),
            nil,
          )

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V8)
        |> or_fail_with("Expected V8")
      }),
      it("uses the standard layout", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x2489E9AD:32, 0x2EE20E00:32, 0x0EC932D5:32, 0xF69181C0:32>>),
            nil,
          )

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
    ]),
    group("the second custom example in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x5c146b14:32, 0x3c524afd:32, 0x938a375d:32, 0x0df1fbf6:32>>),
            nil,
          )

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("5c146b14-3c52-8afd-938a-375d0df1fbf6")
        |> or_fail_with("Expected 5c146b14-3c52-8afd-938a-375d0df1fbf6")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x5c146b14:32, 0x3c524afd:32, 0x938a375d:32, 0x0df1fbf6:32>>),
            nil,
          )

        // Act
        let parsed = from_string("5c146b14-3c52-8afd-938a-375d0df1fbf6")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 5c146b14-3c52-8afd-938a-375d0df1fbf6",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x5c146b14:32, 0x3c524afd:32, 0x938a375d:32, 0x0df1fbf6:32>>),
            nil,
          )

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 5c146b14-3c52-8afd-938a-375d0df1fbf6",
        )
      }),
      it("reports version 8", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x5c146b14:32, 0x3c524afd:32, 0x938a375d:32, 0x0df1fbf6:32>>),
            nil,
          )

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(V8)
        |> or_fail_with("Expected V8")
      }),
      it("uses the standard layout", fn() {
        // Arrange
        let uuid =
          unwrap(
            v8(<<0x5c146b14:32, 0x3c524afd:32, 0x938a375d:32, 0x0df1fbf6:32>>),
            nil,
          )

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Rfc)
        |> or_fail_with("Expected Rfc")
      }),
    ]),
    group("the nil UUID in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid = nil

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("00000000-0000-0000-0000-000000000000")
        |> or_fail_with("Expected 00000000-0000-0000-0000-000000000000")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid = nil

        // Act
        let parsed = from_string("00000000-0000-0000-0000-000000000000")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 00000000-0000-0000-0000-000000000000",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid = nil

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of 00000000-0000-0000-0000-000000000000",
        )
      }),
      it("reports an unknown version, 0", fn() {
        // Arrange
        let uuid = nil

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(0))
        |> or_fail_with("Expected Unknown(0)")
      }),
      it("uses the old NCS layout", fn() {
        // Arrange
        let uuid = nil

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Ncs)
        |> or_fail_with("Expected Ncs")
      }),
    ]),
    group("the max UUID in RFC 9562", [
      it("makes the UUID the standard gives", fn() {
        // Arrange
        let uuid = max

        // Act
        let text = to_string(uuid)

        // Assert
        text
        |> should
        |> be_equal("ffffffff-ffff-ffff-ffff-ffffffffffff")
        |> or_fail_with("Expected ffffffff-ffff-ffff-ffff-ffffffffffff")
      }),
      it("comes back from its text", fn() {
        // Arrange
        let uuid = max

        // Act
        let parsed = from_string("ffffffff-ffff-ffff-ffff-ffffffffffff")

        // Assert
        parsed
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of ffffffff-ffff-ffff-ffff-ffffffffffff",
        )
      }),
      it("comes back from its bytes", fn() {
        // Arrange
        let uuid = max

        // Act
        let read = uuid |> to_bit_array |> from_bit_array

        // Assert
        read
        |> should
        |> be_ok()
        |> be_equal(uuid)
        |> or_fail_with(
          "Expected the UUID of ffffffff-ffff-ffff-ffff-ffffffffffff",
        )
      }),
      it("reports an unknown version, 15", fn() {
        // Arrange
        let uuid = max

        // Act
        let found = version(uuid)

        // Assert
        found
        |> should
        |> be_equal(Unknown(15))
        |> or_fail_with("Expected Unknown(15)")
      }),
      it("uses the reserved layout", fn() {
        // Arrange
        let uuid = max

        // Act
        let found = variant(uuid)

        // Assert
        found
        |> should
        |> be_equal(Future)
        |> or_fail_with("Expected Future")
      }),
    ]),
  ]
}
