//// A seed for `random_blocks`, from the clock.

/// A seed from 1 to 2^32 - 1. Each test prints its seed, so a failed run
/// can be made again.
pub fn new_seed() -> Int {
  system_time_microseconds() % 0xfffffffe + 1
}

@external(erlang, "dream_uuid_test_ffi", "system_time_microseconds")
fn system_time_microseconds() -> Int
