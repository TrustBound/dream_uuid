import dream_uuid.{ClockSequence, FieldOutOfRange, build_v1}

pub fn check_build_v1() -> Bool {
  build_v1(<<0:60>>, 16_384, 0) == Error(FieldOutOfRange(ClockSequence, 16_384))
}
