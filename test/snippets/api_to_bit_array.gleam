import dream_uuid.{nil, to_bit_array}

pub fn check_to_bit_array() -> Bool {
  to_bit_array(nil) == <<0:128>>
}
