import dream_uuid.{
  type ParseError, InvalidCharacter, MissingUrnPrefix, WrongLength,
}
import gleam/int.{to_string}

/// A message for a developer about text that is not a UUID.
pub fn explain(error: ParseError) -> String {
  case error {
    WrongLength(length:) ->
      "a UUID has 36 characters, and this text has " <> to_string(length)
    InvalidCharacter(position:, character:) ->
      "the character "
      <> character
      <> " at position "
      <> to_string(position)
      <> " is not permitted"
    MissingUrnPrefix -> "a URN starts with urn:uuid:"
  }
}
