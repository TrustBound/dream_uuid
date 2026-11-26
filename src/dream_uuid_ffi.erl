%% The Erlang side of dream_uuid: random bits, hashes, clocks and the two
%% counters that keep v7, v1 and v6 in order.
%%
%% The state is one persistent term: an array of two unsigned 64-bit
%% atomics, and the clock sequence and node of v1. Slot 1 holds the last
%% v7 tick (48 bits of milliseconds, then a 12-bit fraction). Slot 2 holds
%% the last v1 or v6 tick (60 bits of 100 ns steps from 1582-10-15). There
%% is no process.
-module(dream_uuid_ffi).

-export([
    init/0,
    init/1,
    random_words/0,
    md5/1,
    sha1/1,
    unix_clock/0,
    gregorian_clock/0,
    next_unix/2,
    next_gregorian/2,
    advance/4,
    v1_fields/0
]).

-on_load(init/0).

-define(STATE, dream_uuid_state).
%% The count of 100 ns steps from 1582-10-15 to 1970-01-01.
-define(GREGORIAN_OFFSET, 16#01B21DD213814000).

%% The code server runs this one time, before any other function of the
%% module can run. A second load finds the state and keeps it.
init() ->
    init(?STATE).

%% Make the state under `Key` if it does not exist.
init(Key) ->
    case persistent_term:get(Key, undefined) of
        undefined ->
            <<ClockSequence:14, _:2, Node:48>> = crypto:strong_rand_bytes(8),
            Clocks = atomics:new(2, [{signed, false}]),
            %% A random node has the multicast bit set (RFC 9562 section 6.10).
            persistent_term:put(Key, {Clocks, ClockSequence, Node bor 16#010000000000});
        _ ->
            ok
    end.

%% 128 random bits as four 32-bit words.
random_words() ->
    <<A:32, B:32, C:32, D:32>> = crypto:strong_rand_bytes(16),
    {A, B, C, D}.

%% The MD5 digest as four 32-bit words. `erlang:md5/1` also works when
%% OpenSSL is in FIPS mode.
md5(Data) ->
    <<A:32, B:32, C:32, D:32>> = erlang:md5(Data),
    {A, B, C, D}.

%% The SHA-1 digest as five 32-bit words.
sha1(Data) ->
    <<A:32, B:32, C:32, D:32, E:32>> = crypto:hash(sha, Data),
    {A, B, C, D, E}.

%% The wall clock as milliseconds and a 12-bit fraction of a millisecond.
unix_clock() ->
    Nanoseconds = os:system_time(nanosecond),
    {Nanoseconds div 1000000, (Nanoseconds rem 1000000) * 4096 div 1000000}.

%% The wall clock as 100 ns steps from 1582-10-15: the high 28 bits and
%% the low 32 bits.
gregorian_clock() ->
    Ticks = os:system_time(nanosecond) div 100 + ?GREGORIAN_OFFSET,
    {Ticks bsr 32, Ticks band 16#FFFFFFFF}.

%% The next v7 tick: the candidate, or one step after the last tick.
next_unix(Milliseconds, Fraction) ->
    Tick = next(1, Milliseconds * 4096 + Fraction),
    {Tick bsr 12, Tick band 4095}.

%% The next v1 or v6 tick: the candidate, or one step after the last tick.
next_gregorian(High, Low) ->
    Tick = next(2, (High bsl 32) bor Low),
    {Tick bsr 32, Tick band 16#FFFFFFFF}.

next(Slot, Candidate) ->
    {Clocks, _, _} = persistent_term:get(?STATE),
    advance(Clocks, Slot, Candidate, atomics:get(Clocks, Slot)).

%% Store the larger of `Candidate` and `Previous + 1`, if the slot still
%% holds `Previous`. Otherwise another process changed the slot first:
%% try again from the value that it stored.
advance(Clocks, Slot, Candidate, Previous) ->
    Next = max(Candidate, Previous + 1),
    case atomics:compare_exchange(Clocks, Slot, Previous, Next) of
        ok -> Next;
        Current -> advance(Clocks, Slot, Candidate, Current)
    end.

%% The clock sequence and the node of v1, made one time when the module
%% loads.
v1_fields() ->
    {_, ClockSequence, Node} = persistent_term:get(?STATE),
    {ClockSequence, Node}.
