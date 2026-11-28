//// Values made by many processes at the same time.

import fixtures/make_many.{make_many}
import gleam/erlang/process.{type Subject, new_subject, receive, send, spawn}
import gleam/list.{filter_map, map, repeat}

/// The lists of `processes` processes that each make `count` values at the
/// same time. Each process ends when its list is done.
pub fn make_in_processes(
  make: fn() -> a,
  processes: Int,
  count: Int,
) -> List(List(a)) {
  let subject = new_subject()
  repeat(Nil, processes)
  |> map(start_maker(make, count, subject, _))
  |> filter_map(receive_list(subject, _))
}

fn start_maker(
  make: fn() -> a,
  count: Int,
  subject: Subject(List(a)),
  _nothing: Nil,
) -> process.Pid {
  spawn(fn() { send(subject, make_many(make, count)) })
}

fn receive_list(
  subject: Subject(List(a)),
  _pid: process.Pid,
) -> Result(List(a), Nil) {
  receive(subject, 60_000)
}
