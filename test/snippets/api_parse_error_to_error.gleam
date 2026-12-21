import dream_errors.{Invalid}
import dream_uuid.{InvalidCharacter, parse_error_to_error}

pub fn check_parse_error_to_error() -> Bool {
  parse_error_to_error(InvalidCharacter(5, "z"))
  == Invalid("Invalid UUID text", InvalidCharacter(5, "z"))
}
