//// Fail the test at the malformed fixture, keeping the complete error value.
//// A nil or max UUID can itself be the expected answer in a boundary test.

import dream_uuid.{type Uuid}

pub fn require_uuid(result: Result(Uuid, error)) -> Uuid {
  let assert Ok(value) = result
  value
}
