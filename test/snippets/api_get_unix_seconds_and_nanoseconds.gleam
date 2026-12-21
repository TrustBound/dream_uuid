import dream_uuid.{get_unix_seconds_and_nanoseconds, max}
import gleam/option.{None}

pub fn check_get_unix_seconds_and_nanoseconds() -> Bool {
  get_unix_seconds_and_nanoseconds(max) == None
}
