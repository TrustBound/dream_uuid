//// Inputs of each length, for the checks of the digests.

import gleam/int.{range}

/// One input for each length from 0 to 200 bytes. Each byte is different
/// from its neighbours, so a byte in the wrong place changes the digest.
pub fn bytes_of_each_length() -> List(BitArray) {
  range(from: 200, to: -1, with: [], run: add_input)
}

fn add_input(found: List(BitArray), size: Int) -> List(BitArray) {
  [bytes_of(size), ..found]
}

fn bytes_of(size: Int) -> BitArray {
  range(from: 0, to: size, with: <<>>, run: fn(bits, index) {
    add_byte(size, bits, index)
  })
}

fn add_byte(size: Int, bits: BitArray, index: Int) -> BitArray {
  <<bits:bits, { { index * 7 + size } % 256 }>>
}
