import dream_errors.{Invalid}
import dream_uuid.{FieldOutOfRange, Node, field_error_to_error}

pub fn check_field_error_to_error() -> Bool {
  field_error_to_error(FieldOutOfRange(Node, -1))
  == Invalid("Invalid UUID field", FieldOutOfRange(Node, -1))
}
