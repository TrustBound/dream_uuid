import dream_uuid.{V7, create_v7_at_clock, version}

pub fn check_create_v7_at_clock() -> Bool {
  version(create_v7_at_clock(0, 0)) == V7
}
