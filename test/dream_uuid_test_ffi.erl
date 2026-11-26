%% Erlang helpers for the tests.
-module(dream_uuid_test_ffi).

-export([
    system_time_microseconds/0,
    advance_from_stale_value/0,
    init_keeps_state/0,
    erlang_md5/1,
    erlang_sha1/1
]).

system_time_microseconds() ->
    os:system_time(microsecond).

%% Give `advance` a previous value that the slot does not hold, as when
%% another process changed the slot first. The slot holds 10, the caller
%% read 3, and the candidate is 5. The first exchange fails, the second
%% starts from 10 and stores 11.
advance_from_stale_value() ->
    Clocks = atomics:new(1, [{signed, false}]),
    atomics:put(Clocks, 1, 10),
    dream_uuid_ffi:advance(Clocks, 1, 5, 3).

%% Make the state under a new key, then run `init` again for that key.
%% True when the second run keeps the state of the first.
init_keeps_state() ->
    Key = {dream_uuid_test, make_ref()},
    ok = dream_uuid_ffi:init(Key),
    First = persistent_term:get(Key),
    ok = dream_uuid_ffi:init(Key),
    Kept = persistent_term:get(Key) =:= First,
    persistent_term:erase(Key),
    Kept.

erlang_md5(Data) ->
    erlang:md5(Data).

erlang_sha1(Data) ->
    crypto:hash(sha, Data).
