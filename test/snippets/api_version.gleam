import dream_uuid.{V1, namespace_dns, version}

pub fn check_version() -> Bool {
  version(namespace_dns) == V1
}
