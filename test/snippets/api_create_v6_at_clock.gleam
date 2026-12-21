import dream_uuid.{V6, create_v6_at_clock, version}

pub fn check_create_v6_at_clock() -> Bool {
  version(create_v6_at_clock(0, 0)) == V6
}
