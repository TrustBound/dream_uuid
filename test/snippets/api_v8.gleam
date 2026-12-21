import dream_uuid.{SizeError, v8}

pub fn check_v8() -> Bool {
  v8(<<1, 2>>) == Error(SizeError(128, 16))
}
