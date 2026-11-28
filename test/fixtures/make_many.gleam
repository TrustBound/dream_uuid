//// Many values from one function, in one process.

import gleam/list.{map, repeat}

/// `count` values from `make`, in the order of the calls.
pub fn make_many(make: fn() -> a, count: Int) -> List(a) {
  repeat(Nil, count) |> map(call(make, _))
}

fn call(make: fn() -> a, _nothing: Nil) -> a {
  make()
}
