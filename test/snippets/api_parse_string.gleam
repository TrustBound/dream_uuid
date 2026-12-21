import dream_uuid.{nil, parse_string}

pub fn check_parse_string() -> Bool {
  parse_string("00000000-0000-0000-0000-000000000000") == Ok(nil)
}
