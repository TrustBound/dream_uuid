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
    random_words/0,
    md5/1,
    sha1/1
]).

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
