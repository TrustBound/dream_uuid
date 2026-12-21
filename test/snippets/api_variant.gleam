import dream_uuid.{Rfc, namespace_url, variant}

pub fn check_variant() -> Bool {
  variant(namespace_url) == Rfc
}
