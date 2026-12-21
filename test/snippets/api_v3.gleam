import dream_uuid.{V3, namespace_dns, v3, version}

pub fn check_v3() -> Bool {
  version(v3(namespace_dns, "example.org")) == V3
}
