import dream_uuid.{FieldOutOfRange, RandA, build_v7}

pub fn check_build_v7() -> Bool {
  build_v7(0, 4096, <<0:62>>) == Error(FieldOutOfRange(RandA, 4096))
}
