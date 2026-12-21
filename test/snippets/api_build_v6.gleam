import dream_uuid.{FieldOutOfRange, Node, build_v6}

pub fn check_build_v6() -> Bool {
  build_v6(<<0:60>>, 0, -1) == Error(FieldOutOfRange(Node, -1))
}
