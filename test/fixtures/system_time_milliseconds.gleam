//// The wall clock, from Erlang.

/// The Unix time in milliseconds.
pub fn system_time_milliseconds() -> Int {
  system_time_microseconds() / 1000
}

@external(erlang, "dream_uuid_test_ffi", "system_time_microseconds")
fn system_time_microseconds() -> Int
