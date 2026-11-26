//// The test vectors of RFC 9562 Appendix A and Appendix B, and the nil and
//// max UUIDs of sections 5.9 and 5.10.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import dream_uuid.{
  type Uuid, type Variant, type Version, Future, Ncs, Rfc, Unknown, V1, V3, V4,
  V5, V6, V7, V8, clock_sequence, from_bit_array, from_string, max,
  namespace_dns, nil, node, to_bit_array, to_string, unix_milliseconds, v1_from,
  v3, v4_from, v5, v6_from, v7_from, v8, variant, version,
}
import gleam/list.{filter, flat_map, flatten, map}
import gleam/option.{Some}
import gleam/result.{unwrap}
import gleam/string.{inspect}

type Vector {
  Vector(
    name: String,
    make: fn() -> Uuid,
    text: String,
    version: Version,
    variant: Variant,
  )
}

/// The 60-bit timestamp, clock sequence and node of A.1 and A.5.
const timestamp = <<0x1EC9414:28, 0xC232AB00:32>>

const a1_clock_sequence = 0x33C8

const a1_node = 0x9F6BDECED846

fn vectors() -> List(Vector) {
  [
    Vector(
      "A.1 v1",
      fn() { unwrap(v1_from(timestamp, a1_clock_sequence, a1_node), nil) },
      "c232ab00-9414-11ec-b3c8-9f6bdeced846",
      V1,
      Rfc,
    ),
    Vector(
      "A.2 v3",
      fn() { v3(namespace_dns, "www.example.com") },
      "5df41881-3aed-3515-88a7-2f4a814cf09e",
      V3,
      Rfc,
    ),
    Vector(
      "A.3 v4",
      fn() {
        unwrap(
          v4_from(<<0x919108f7:32, 0x52d13320:32, 0x5bacf847:32, 0xdb4148a8:32>>),
          nil,
        )
      },
      "919108f7-52d1-4320-9bac-f847db4148a8",
      V4,
      Rfc,
    ),
    Vector(
      "A.4 v5",
      fn() { v5(namespace_dns, "www.example.com") },
      "2ed6657d-e927-568b-95e1-2665a8aea6a2",
      V5,
      Rfc,
    ),
    Vector(
      "A.5 v6",
      fn() { unwrap(v6_from(timestamp, a1_clock_sequence, a1_node), nil) },
      "1ec9414c-232a-6b00-b3c8-9f6bdeced846",
      V6,
      Rfc,
    ),
    Vector(
      "A.6 v7",
      fn() {
        unwrap(
          v7_from(0x017F22E279B0, 0xCC3, <<0x18C4DC0C:30, 0x0C07398F:32>>),
          nil,
        )
      },
      "017f22e2-79b0-7cc3-98c4-dc0c0c07398f",
      V7,
      Rfc,
    ),
    Vector(
      "B.1 v8",
      fn() {
        unwrap(
          v8(<<0x2489E9AD:32, 0x2EE20E00:32, 0x0EC932D5:32, 0xF69181C0:32>>),
          nil,
        )
      },
      "2489e9ad-2ee2-8e00-8ec9-32d5f69181c0",
      V8,
      Rfc,
    ),
    Vector(
      "B.2 v8",
      fn() {
        // The first 16 bytes of SHA-256 of the DNS namespace and
        // "www.example.com".
        unwrap(
          v8(<<0x5c146b14:32, 0x3c524afd:32, 0x938a375d:32, 0x0df1fbf6:32>>),
          nil,
        )
      },
      "5c146b14-3c52-8afd-938a-375d0df1fbf6",
      V8,
      Rfc,
    ),
    Vector(
      "5.9 nil",
      fn() { nil },
      "00000000-0000-0000-0000-000000000000",
      Unknown(0),
      Ncs,
    ),
    Vector(
      "5.10 max",
      fn() { max },
      "ffffffff-ffff-ffff-ffff-ffffffffffff",
      Unknown(15),
      Future,
    ),
  ]
}

pub fn tests() -> TestSuite {
  describe("the vectors of RFC 9562", [
    group("each vector", flat_map(vectors(), vector_tests)),
    group("the time fields of A.1, A.5 and A.6", time_tests()),
  ])
}

fn vector_tests(vector: Vector) -> List(UnitNode) {
  [
    it(vector.name <> " gives " <> vector.text, fn() {
      // Arrange
      let uuid = vector.make()

      // Act
      let text = to_string(uuid)

      // Assert
      text
      |> should
      |> be_equal(vector.text)
      |> or_fail_with("Expected " <> vector.text)
    }),
    it(vector.name <> " comes back from its text", fn() {
      // Act
      let parsed = from_string(vector.text)

      // Assert
      parsed
      |> should
      |> be_equal(Ok(vector.make()))
      |> or_fail_with("Expected the UUID of " <> vector.text)
    }),
    it(vector.name <> " comes back from its bytes", fn() {
      // Act
      let read = vector.make() |> to_bit_array |> from_bit_array

      // Assert
      read
      |> should
      |> be_equal(Ok(vector.make()))
      |> or_fail_with("Expected the UUID of " <> vector.text)
    }),
    it(vector.name <> " has the version " <> inspect(vector.version), fn() {
      // Act
      let found = version(vector.make())

      // Assert
      found
      |> should
      |> be_equal(vector.version)
      |> or_fail_with("Expected " <> inspect(vector.version))
    }),
    it(vector.name <> " has the variant " <> inspect(vector.variant), fn() {
      // Act
      let found = variant(vector.make())

      // Assert
      found
      |> should
      |> be_equal(vector.variant)
      |> or_fail_with("Expected " <> inspect(vector.variant))
    }),
  ]
}

fn time_tests() -> List(UnitNode) {
  let gregorian =
    vectors()
    |> filter(fn(vector) { vector.version == V1 || vector.version == V6 })
  flatten([
    map(
      filter(vectors(), fn(vector) {
        vector.version == V1 || vector.version == V6 || vector.version == V7
      }),
      fn(vector) {
        it(vector.name <> " has the time 1645557742000 ms", fn() {
          // Act
          let found = unix_milliseconds(vector.make())

          // Assert
          found
          |> should
          |> be_equal(Some(1_645_557_742_000))
          |> or_fail_with("Expected Some(1645557742000)")
        })
      },
    ),
    map(gregorian, fn(vector) {
      it(vector.name <> " gives its clock sequence back", fn() {
        // Act
        let found = clock_sequence(vector.make())

        // Assert
        found
        |> should
        |> be_equal(Some(a1_clock_sequence))
        |> or_fail_with("Expected Some(0x33C8)")
      })
    }),
    map(gregorian, fn(vector) {
      it(vector.name <> " gives its node back", fn() {
        // Act
        let found = node(vector.make())

        // Assert
        found
        |> should
        |> be_equal(Some(a1_node))
        |> or_fail_with("Expected Some(0x9F6BDECED846)")
      })
    }),
  ])
}
