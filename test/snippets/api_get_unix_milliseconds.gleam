import dream_uuid.{get_unix_milliseconds, nil}
import gleam/option.{None}

pub fn check_get_unix_milliseconds() -> Bool {
  get_unix_milliseconds(nil) == None
}
