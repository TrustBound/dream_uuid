import dream_uuid.{FieldOutOfRange, UnixMilliseconds, create_v7_at}

pub fn check_create_v7_at() -> Bool {
  create_v7_at(-1) == Error(FieldOutOfRange(UnixMilliseconds, -1))
}
