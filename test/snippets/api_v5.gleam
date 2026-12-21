import dream_uuid.{V5, namespace_dns, v5, version}

pub fn check_v5() -> Bool {
  version(v5(namespace_dns, "example.org")) == V5
}
