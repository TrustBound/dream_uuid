import dream_uuid.{nil, parse_urn}

pub fn check_parse_urn() -> Bool {
  parse_urn("urn:uuid:00000000-0000-0000-0000-000000000000") == Ok(nil)
}
