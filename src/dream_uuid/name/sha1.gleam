//// SHA-1 (RFC 3174) in pure Gleam. The JavaScript target uses it for v5
//// UUIDs, because a browser has no synchronous hash. The Erlang target
//// uses `crypto:hash/2`. Each value stays below 2^32, so no value loses
//// bits in a JavaScript number.

import gleam/bit_array.{bit_size}
import gleam/int.{
  bitwise_and, bitwise_exclusive_or, bitwise_or, bitwise_shift_left,
  bitwise_shift_right,
}

/// The SHA-1 digest of `data`, as five 32-bit words in big-endian order.
/// `data` must be whole bytes.
///  Use this to verify legacy UUID name inputs across runtimes.
/// Use the UUID constructors for ordinary names.
///
/// ## Example
///
/// ### Check sha1 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_sha1.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid/name/sha1.{sha1}
///
/// pub fn check_sha1() -> Bool {
///   sha1(<<"abc":utf8>>)
///   == #(0xa9993e36, 0x4706816a, 0xba3e2571, 0x7850c26c, 0x9cd0d89d)
/// }
/// ```
pub fn sha1(data: BitArray) -> #(Int, Int, Int, Int, Int) {
  let bits = bit_size(data)
  let zero_bits = { 55 - bits / 8 % 64 + 64 } % 64 * 8
  let message = <<
    data:bits,
    0x80,
    0:size(zero_bits),
    { bits / 0x100000000 }:32,
    { bits % 0x100000000 }:32,
  >>
  blocks(message, #(0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476, 0xc3d2e1f0))
}

fn blocks(
  message: BitArray,
  state: #(Int, Int, Int, Int, Int),
) -> #(Int, Int, Int, Int, Int) {
  case message {
    <<
      w0:32,
      w1:32,
      w2:32,
      w3:32,
      w4:32,
      w5:32,
      w6:32,
      w7:32,
      w8:32,
      w9:32,
      w10:32,
      w11:32,
      w12:32,
      w13:32,
      w14:32,
      w15:32,
      rest:bits,
    >> -> {
      let #(h0, h1, h2, h3, h4) = state
      let #(a, b, c, d, e) =
        rounds(0, state, #(w0, w1, w2, w3, w4, w5, w6, w7), #(
          w8,
          w9,
          w10,
          w11,
          w12,
          w13,
          w14,
          w15,
        ))
      blocks(rest, #(add(h0, a), add(h1, b), add(h2, c), add(h3, d), add(h4, e)))
    }
    _ -> state
  }
}

/// One round for each `round` from 0 to 79. The two tuples hold the
/// message schedule from `round` to `round + 15`. Each round uses the
/// first word, and adds the word for `round + 16` at the end.
fn rounds(
  round: Int,
  state: #(Int, Int, Int, Int, Int),
  low: #(Int, Int, Int, Int, Int, Int, Int, Int),
  high: #(Int, Int, Int, Int, Int, Int, Int, Int),
) -> #(Int, Int, Int, Int, Int) {
  case round {
    80 -> state
    _ -> {
      let #(a, b, c, d, e) = state
      let #(w0, w1, w2, w3, w4, w5, w6, w7) = low
      let #(w8, w9, w10, w11, w12, w13, w14, w15) = high
      let #(mixed, constant) = function(round, b, c, d)
      let temp =
        { apply_left_rotation(a, 5) + mixed + e + constant + w0 } % 0x100000000
      let next =
        apply_left_rotation(
          bitwise_exclusive_or(
            bitwise_exclusive_or(w13, w8),
            bitwise_exclusive_or(w2, w0),
          ),
          1,
        )
      rounds(
        round + 1,
        #(temp, a, apply_left_rotation(b, 30), c, d),
        #(w1, w2, w3, w4, w5, w6, w7, w8),
        #(w9, w10, w11, w12, w13, w14, w15, next),
      )
    }
  }
}

/// The function and the constant of a round.
fn function(round: Int, b: Int, c: Int, d: Int) -> #(Int, Int) {
  case round {
    _ if round < 20 -> #(
      bitwise_or(
        bitwise_and(b, c),
        bitwise_and(bitwise_exclusive_or(b, 0xffffffff), d),
      ),
      0x5a827999,
    )
    _ if round < 40 -> #(parity(b, c, d), 0x6ed9eba1)
    _ if round < 60 -> #(
      bitwise_or(
        bitwise_or(bitwise_and(b, c), bitwise_and(b, d)),
        bitwise_and(c, d),
      ),
      0x8f1bbcdc,
    )
    _ -> #(parity(b, c, d), 0xca62c1d6)
  }
}

fn parity(b: Int, c: Int, d: Int) -> Int {
  bitwise_exclusive_or(bitwise_exclusive_or(b, c), d)
}

fn add(x: Int, y: Int) -> Int {
  { x + y } % 0x100000000
}

fn apply_left_rotation(x: Int, shift: Int) -> Int {
  let kept = bitwise_and(x, bitwise_shift_left(1, 32 - shift) - 1)
  bitwise_or(
    bitwise_shift_left(kept, shift),
    bitwise_shift_right(x, 32 - shift),
  )
}
