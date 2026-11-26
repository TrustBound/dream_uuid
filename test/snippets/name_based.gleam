import dream_uuid.{type Uuid, namespace_url, v5}

/// The same ID for the same URL, on each run and on each machine.
pub fn id_of_url(url: String) -> Uuid {
  v5(namespace_url, url)
}
