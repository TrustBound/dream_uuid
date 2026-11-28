//// Random UUIDs of any version and variant, from a seed.

import dream_uuid.{type Uuid, from_bit_array, nil}
import fixtures/random_blocks.{random_blocks}
import gleam/list.{map}
import gleam/result.{unwrap}

/// `count` UUIDs from the random values of `random_blocks`. The same seed
/// gives the same UUIDs.
pub fn random_uuids(seed: Int, count: Int) -> List(Uuid) {
  random_blocks(seed, count) |> map(uuid_of)
}

fn uuid_of(bytes: BitArray) -> Uuid {
  unwrap(from_bit_array(bytes), nil)
}
