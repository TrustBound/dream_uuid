import dream_uuid.{nil, parse_bytes}

pub fn check_parse_bytes() -> Bool {
  parse_bytes(<<0:128>>) == Ok(nil)
}
