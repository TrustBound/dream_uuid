import dream_uuid/name/sha1.{sha1}

pub fn check_sha1() -> Bool {
  sha1(<<"abc":utf8>>)
  == #(0xa9993e36, 0x4706816a, 0xba3e2571, 0x7850c26c, 0x9cd0d89d)
}
