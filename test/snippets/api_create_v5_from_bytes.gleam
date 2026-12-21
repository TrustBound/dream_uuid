import dream_uuid.{create_v5_from_bytes, namespace_dns, v5}

pub fn check_create_v5_from_bytes() -> Bool {
  create_v5_from_bytes(namespace_dns, <<"example.org":utf8>>)
  == Ok(v5(namespace_dns, "example.org"))
}
