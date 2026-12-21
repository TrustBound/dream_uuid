import dream_uuid.{V7, v7, version}

pub fn check_v7() -> Bool {
  version(v7()) == V7
}
