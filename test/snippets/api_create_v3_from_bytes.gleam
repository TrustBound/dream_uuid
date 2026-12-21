import dream_uuid.{create_v3_from_bytes, namespace_dns, v3}

pub fn check_create_v3_from_bytes() -> Bool {
  create_v3_from_bytes(namespace_dns, <<"example.org":utf8>>)
  == Ok(v3(namespace_dns, "example.org"))
}
