//// Random values of 16 bytes from a seeded xorshift32 source, so a failed
//// run can be made again from its seed.

import gleam/int.{
  bitwise_and, bitwise_exclusive_or, bitwise_shift_left, bitwise_shift_right,
}
import gleam/list.{reverse}

/// `count` values of 16 bytes from a seed. The same seed gives the same
/// values.
pub fn random_blocks(seed: Int, count: Int) -> List(BitArray) {
  blocks(seed, count, [])
}

fn blocks(state: Int, count: Int, found: List(BitArray)) -> List(BitArray) {
  case count {
    0 -> reverse(found)
    _ -> {
      let a = next_word(state)
      let b = next_word(a)
      let c = next_word(b)
      let d = next_word(c)
      blocks(d, count - 1, [<<a:32, b:32, c:32, d:32>>, ..found])
    }
  }
}

/// The next state of a xorshift32 source. Each value stays below 2^32.
fn next_word(state: Int) -> Int {
  let shifted_left =
    bitwise_exclusive_or(
      state,
      bitwise_and(bitwise_shift_left(state, 13), 0xffffffff),
    )
  let shifted_right =
    bitwise_exclusive_or(shifted_left, bitwise_shift_right(shifted_left, 17))
  bitwise_exclusive_or(
    shifted_right,
    bitwise_and(bitwise_shift_left(shifted_right, 5), 0xffffffff),
  )
}
