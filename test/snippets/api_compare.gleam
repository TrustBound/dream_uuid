import dream_uuid.{compare, max, nil}
import gleam/order.{Lt}

pub fn check_compare() -> Bool {
  compare(nil, max) == Lt
}
