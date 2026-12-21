import dream_uuid.{nil, to_urn_string}

pub fn check_to_urn_string() -> Bool {
  to_urn_string(nil) == "urn:uuid:00000000-0000-0000-0000-000000000000"
}
