//// MD5 (RFC 1321) in pure Gleam. The JavaScript target uses it for v3
//// UUIDs, because a browser has no synchronous hash. The Erlang target
//// uses `erlang:md5/1`. Each value stays below 2^32, so no value loses
//// bits in a JavaScript number.

import gleam/bit_array.{bit_size}
import gleam/int.{
  bitwise_and, bitwise_exclusive_or, bitwise_or, bitwise_shift_left,
  bitwise_shift_right,
}

/// The first 16 bytes of the MD5 digest of `data`, as four 32-bit words
/// in big-endian order. `data` must be whole bytes.
///  Use this to verify legacy UUID name inputs across runtimes.
/// Use the UUID constructors for ordinary names.
///
/// ## Example
///
/// ### Check md5 <a href="https://github.com/TrustBound/dream_uuid/blob/2.0.0/test/snippets/api_md5.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_uuid/name/md5.{md5}
///
/// pub fn check_md5() -> Bool {
///   md5(<<"abc":utf8>>) == #(0x90015098, 0x3cd24fb0, 0xd6963f7d, 0x28e17f72)
/// }
/// ```
pub fn md5(data: BitArray) -> #(Int, Int, Int, Int) {
  let bits = bit_size(data)
  let zero_bits = { 55 - bits / 8 % 64 + 64 } % 64 * 8
  let message = <<
    data:bits,
    0x80,
    0:size(zero_bits),
    { bits % 0x100000000 }:32-little,
    { bits / 0x100000000 }:32-little,
  >>
  let #(a, b, c, d) =
    blocks(message, 0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476)
  #(swap(a), swap(b), swap(c), swap(d))
}

fn blocks(
  message: BitArray,
  a: Int,
  b: Int,
  c: Int,
  d: Int,
) -> #(Int, Int, Int, Int) {
  case message {
    <<
      x0:32-little,
      x1:32-little,
      x2:32-little,
      x3:32-little,
      x4:32-little,
      x5:32-little,
      x6:32-little,
      x7:32-little,
      x8:32-little,
      x9:32-little,
      x10:32-little,
      x11:32-little,
      x12:32-little,
      x13:32-little,
      x14:32-little,
      x15:32-little,
      rest:bits,
    >> -> {
      let #(a2, b2, c2, d2) =
        block(#(a, b, c, d), #(x0, x1, x2, x3, x4, x5, x6, x7), #(
          x8,
          x9,
          x10,
          x11,
          x12,
          x13,
          x14,
          x15,
        ))
      blocks(rest, add(a, a2), add(b, b2), add(c, c2), add(d, d2))
    }
    _ -> #(a, b, c, d)
  }
}

fn block(
  state: #(Int, Int, Int, Int),
  low: #(Int, Int, Int, Int, Int, Int, Int, Int),
  high: #(Int, Int, Int, Int, Int, Int, Int, Int),
) -> #(Int, Int, Int, Int) {
  let #(a, b, c, d) = state
  let #(x0, x1, x2, x3, x4, x5, x6, x7) = low
  let #(x8, x9, x10, x11, x12, x13, x14, x15) = high
  let a = step(ff, a, b, c, d, x0, 7, 0xd76aa478)
  let d = step(ff, d, a, b, c, x1, 12, 0xe8c7b756)
  let c = step(ff, c, d, a, b, x2, 17, 0x242070db)
  let b = step(ff, b, c, d, a, x3, 22, 0xc1bdceee)
  let a = step(ff, a, b, c, d, x4, 7, 0xf57c0faf)
  let d = step(ff, d, a, b, c, x5, 12, 0x4787c62a)
  let c = step(ff, c, d, a, b, x6, 17, 0xa8304613)
  let b = step(ff, b, c, d, a, x7, 22, 0xfd469501)
  let a = step(ff, a, b, c, d, x8, 7, 0x698098d8)
  let d = step(ff, d, a, b, c, x9, 12, 0x8b44f7af)
  let c = step(ff, c, d, a, b, x10, 17, 0xffff5bb1)
  let b = step(ff, b, c, d, a, x11, 22, 0x895cd7be)
  let a = step(ff, a, b, c, d, x12, 7, 0x6b901122)
  let d = step(ff, d, a, b, c, x13, 12, 0xfd987193)
  let c = step(ff, c, d, a, b, x14, 17, 0xa679438e)
  let b = step(ff, b, c, d, a, x15, 22, 0x49b40821)
  let a = step(gg, a, b, c, d, x1, 5, 0xf61e2562)
  let d = step(gg, d, a, b, c, x6, 9, 0xc040b340)
  let c = step(gg, c, d, a, b, x11, 14, 0x265e5a51)
  let b = step(gg, b, c, d, a, x0, 20, 0xe9b6c7aa)
  let a = step(gg, a, b, c, d, x5, 5, 0xd62f105d)
  let d = step(gg, d, a, b, c, x10, 9, 0x02441453)
  let c = step(gg, c, d, a, b, x15, 14, 0xd8a1e681)
  let b = step(gg, b, c, d, a, x4, 20, 0xe7d3fbc8)
  let a = step(gg, a, b, c, d, x9, 5, 0x21e1cde6)
  let d = step(gg, d, a, b, c, x14, 9, 0xc33707d6)
  let c = step(gg, c, d, a, b, x3, 14, 0xf4d50d87)
  let b = step(gg, b, c, d, a, x8, 20, 0x455a14ed)
  let a = step(gg, a, b, c, d, x13, 5, 0xa9e3e905)
  let d = step(gg, d, a, b, c, x2, 9, 0xfcefa3f8)
  let c = step(gg, c, d, a, b, x7, 14, 0x676f02d9)
  let b = step(gg, b, c, d, a, x12, 20, 0x8d2a4c8a)
  let a = step(hh, a, b, c, d, x5, 4, 0xfffa3942)
  let d = step(hh, d, a, b, c, x8, 11, 0x8771f681)
  let c = step(hh, c, d, a, b, x11, 16, 0x6d9d6122)
  let b = step(hh, b, c, d, a, x14, 23, 0xfde5380c)
  let a = step(hh, a, b, c, d, x1, 4, 0xa4beea44)
  let d = step(hh, d, a, b, c, x4, 11, 0x4bdecfa9)
  let c = step(hh, c, d, a, b, x7, 16, 0xf6bb4b60)
  let b = step(hh, b, c, d, a, x10, 23, 0xbebfbc70)
  let a = step(hh, a, b, c, d, x13, 4, 0x289b7ec6)
  let d = step(hh, d, a, b, c, x0, 11, 0xeaa127fa)
  let c = step(hh, c, d, a, b, x3, 16, 0xd4ef3085)
  let b = step(hh, b, c, d, a, x6, 23, 0x04881d05)
  let a = step(hh, a, b, c, d, x9, 4, 0xd9d4d039)
  let d = step(hh, d, a, b, c, x12, 11, 0xe6db99e5)
  let c = step(hh, c, d, a, b, x15, 16, 0x1fa27cf8)
  let b = step(hh, b, c, d, a, x2, 23, 0xc4ac5665)
  let a = step(ii, a, b, c, d, x0, 6, 0xf4292244)
  let d = step(ii, d, a, b, c, x7, 10, 0x432aff97)
  let c = step(ii, c, d, a, b, x14, 15, 0xab9423a7)
  let b = step(ii, b, c, d, a, x5, 21, 0xfc93a039)
  let a = step(ii, a, b, c, d, x12, 6, 0x655b59c3)
  let d = step(ii, d, a, b, c, x3, 10, 0x8f0ccc92)
  let c = step(ii, c, d, a, b, x10, 15, 0xffeff47d)
  let b = step(ii, b, c, d, a, x1, 21, 0x85845dd1)
  let a = step(ii, a, b, c, d, x8, 6, 0x6fa87e4f)
  let d = step(ii, d, a, b, c, x15, 10, 0xfe2ce6e0)
  let c = step(ii, c, d, a, b, x6, 15, 0xa3014314)
  let b = step(ii, b, c, d, a, x13, 21, 0x4e0811a1)
  let a = step(ii, a, b, c, d, x4, 6, 0xf7537e82)
  let d = step(ii, d, a, b, c, x11, 10, 0xbd3af235)
  let c = step(ii, c, d, a, b, x2, 15, 0x2ad7d2bb)
  let b = step(ii, b, c, d, a, x9, 21, 0xeb86d391)
  #(a, b, c, d)
}

fn step(
  function: fn(Int, Int, Int) -> Int,
  a: Int,
  b: Int,
  c: Int,
  d: Int,
  x: Int,
  shift: Int,
  constant: Int,
) -> Int {
  add(
    b,
    apply_left_rotation(
      { a + function(b, c, d) + x + constant } % 0x100000000,
      shift,
    ),
  )
}

fn ff(x: Int, y: Int, z: Int) -> Int {
  bitwise_or(bitwise_and(x, y), bitwise_and(not(x), z))
}

fn gg(x: Int, y: Int, z: Int) -> Int {
  bitwise_or(bitwise_and(x, z), bitwise_and(y, not(z)))
}

fn hh(x: Int, y: Int, z: Int) -> Int {
  bitwise_exclusive_or(bitwise_exclusive_or(x, y), z)
}

fn ii(x: Int, y: Int, z: Int) -> Int {
  bitwise_exclusive_or(y, bitwise_or(x, not(z)))
}

fn not(x: Int) -> Int {
  bitwise_exclusive_or(x, 0xffffffff)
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

/// The word with its four bytes in the opposite order.
fn swap(x: Int) -> Int {
  bitwise_shift_left(bitwise_and(x, 0xff), 24)
  + bitwise_shift_left(bitwise_and(bitwise_shift_right(x, 8), 0xff), 16)
  + bitwise_shift_left(bitwise_and(bitwise_shift_right(x, 16), 0xff), 8)
  + bitwise_shift_right(x, 24)
}
