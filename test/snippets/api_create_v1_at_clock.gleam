import dream_uuid.{V1, create_v1_at_clock, version}

pub fn check_create_v1_at_clock() -> Bool {
  version(create_v1_at_clock(0, 0)) == V1
}
