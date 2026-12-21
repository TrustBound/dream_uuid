import dream_errors.{Invalid}
import dream_uuid.{SizeError, size_error_to_error}

pub fn check_size_error_to_error() -> Bool {
  size_error_to_error(SizeError(128, 64))
  == Invalid("Invalid UUID input size", SizeError(128, 64))
}
