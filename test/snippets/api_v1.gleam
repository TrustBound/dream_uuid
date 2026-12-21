import dream_uuid.{V1, v1, version}

pub fn check_v1() -> Bool {
  version(v1()) == V1
}
