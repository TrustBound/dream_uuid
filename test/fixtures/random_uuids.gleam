//// Random UUIDs of any version and variant, from a seed.

import dream_uuid.{type Uuid, parse_bytes}
import fixtures/random_blocks.{random_blocks}
import fixtures/required_uuid.{require_uuid}
import gleam/list.{map}

/// `count` UUIDs from the random values of `random_blocks`. The same seed
/// gives the same UUIDs.
pub fn random_uuids(seed: Int, count: Int) -> List(Uuid) {
  random_blocks(seed, count) |> map(uuid_of)
}

fn uuid_of(bytes: BitArray) -> Uuid {
  require_uuid(parse_bytes(bytes))
}
