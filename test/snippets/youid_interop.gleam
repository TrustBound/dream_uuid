import dream_uuid.{type ParseError, parse_string}
import youid/uuid.{from_string} as youid

/// A youid UUID from a dream_uuid UUID. The text form carries each
/// 128-bit value. `youid.from_bit_array` refuses some of them.
pub fn to_youid(uuid: dream_uuid.Uuid) -> Result(youid.Uuid, Nil) {
  uuid |> dream_uuid.to_string |> from_string
}

/// A dream_uuid UUID from a youid UUID.
pub fn from_youid(uuid: youid.Uuid) -> Result(dream_uuid.Uuid, ParseError) {
  uuid |> youid.to_string |> parse_string
}
