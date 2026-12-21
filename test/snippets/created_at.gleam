import dream_uuid.{type Uuid, get_unix_seconds_and_nanoseconds}
import gleam/option.{type Option, map}
import gleam/time/timestamp.{type Timestamp, from_unix_seconds_and_nanoseconds}

/// The time of a v1, v6 or v7 UUID, as a `gleam/time` timestamp. `None`
/// for each other UUID.
pub fn created_at(uuid: Uuid) -> Option(Timestamp) {
  get_unix_seconds_and_nanoseconds(uuid)
  |> map(fn(time) { from_unix_seconds_and_nanoseconds(time.0, time.1) })
}
