import dream_uuid.{max, to_string}

pub fn check_to_string() -> Bool {
  to_string(max) == "ffffffff-ffff-ffff-ffff-ffffffffffff"
}
