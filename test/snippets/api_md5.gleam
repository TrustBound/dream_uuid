import dream_uuid/name/md5.{md5}

pub fn check_md5() -> Bool {
  md5(<<"abc":utf8>>) == #(0x90015098, 0x3cd24fb0, 0xd6963f7d, 0x28e17f72)
}
