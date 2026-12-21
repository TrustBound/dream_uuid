import dream_uuid.{V6, v6, version}

pub fn check_v6() -> Bool {
  version(v6()) == V6
}
