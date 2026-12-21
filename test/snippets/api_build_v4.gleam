import dream_uuid.{SizeError, build_v4}

pub fn check_build_v4() -> Bool {
  build_v4(<<0:32>>) == Error(SizeError(128, 32))
}
