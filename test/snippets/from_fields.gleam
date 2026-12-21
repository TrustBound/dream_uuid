import dream_uuid.{type FieldError, type Uuid, build_v7}

/// The v7 UUID of RFC 9562 Appendix A.6. `rand_b` has 62 bits, more than a
/// JavaScript number holds exactly, so it is a bit array of two parts.
pub fn rfc_v7() -> Result(Uuid, FieldError) {
  build_v7(unix_milliseconds: 0x017F22E279B0, rand_a: 0xCC3, rand_b: <<
    0x18C4DC0C:30,
    0x0C07398F:32,
  >>)
}
