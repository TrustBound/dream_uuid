import dream_uuid.{namespace_dns, node}
import gleam/option.{Some}

pub fn check_node() -> Bool {
  node(namespace_dns) == Some(0x00c04fd430c8)
}
