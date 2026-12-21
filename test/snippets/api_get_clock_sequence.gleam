import dream_uuid.{get_clock_sequence, namespace_dns}
import gleam/option.{Some}

pub fn check_get_clock_sequence() -> Bool {
  get_clock_sequence(namespace_dns) == Some(0x00b4)
}
