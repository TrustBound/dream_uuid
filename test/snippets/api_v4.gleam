import dream_uuid.{V4, v4, version}

pub fn check_v4() -> Bool {
  version(v4()) == V4
}
