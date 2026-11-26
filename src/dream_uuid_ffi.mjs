// The JavaScript side of dream_uuid: random bits, clocks and the two
// counters that keep v7, v1 and v6 in order.
//
// Each counter is a BigInt at module level, so no value above 2^53 is ever
// a JavaScript number. JavaScript runs one call at a time in a realm, so
// the counters need no lock. Each worker has its own realm and its own
// counters.

// The count of 100 ns steps from 1582-10-15 to 1970-01-01.
const GREGORIAN_OFFSET = 0x01b21dd213814000n;

// The last v7 tick: 48 bits of milliseconds, then a 12-bit fraction.
let unixTick = 0n;
// The last v1 or v6 tick: 60 bits of 100 ns steps from 1582-10-15.
let gregorianTick = 0n;

function words(count) {
  const values = new Uint32Array(count);
  globalThis.crypto.getRandomValues(values);
  return values;
}

// The clock sequence and the node of v1, made one time when the module
// loads. A random node has the multicast bit set (RFC 9562 section 6.10).
const fields = words(2);
const v1ClockSequence = fields[0] >>> 18;
const v1Node =
  ((fields[0] & 0xffff) | 0x0100) * 0x100000000 + fields[1];

export function random_words() {
  const values = words(4);
  return [values[0], values[1], values[2], values[3]];
}

// The wall clock as milliseconds and a 12-bit fraction. `Date.now()` has
// steps of 1 ms, so the fraction is 0 and the counter orders the UUIDs of
// one millisecond.
export function unix_clock() {
  return [Date.now(), 0];
}

// The wall clock as 100 ns steps from 1582-10-15: the high 28 bits and the
// low 32 bits.
export function gregorian_clock() {
  const ticks = BigInt(Date.now()) * 10000n + GREGORIAN_OFFSET;
  return [Number(ticks >> 32n), Number(ticks & 0xffffffffn)];
}

export function next_unix(milliseconds, fraction) {
  const candidate = BigInt(milliseconds) * 4096n + BigInt(fraction);
  unixTick = candidate > unixTick ? candidate : unixTick + 1n;
  return [Number(unixTick >> 12n), Number(unixTick & 4095n)];
}

export function next_gregorian(high, low) {
  const candidate = (BigInt(high) << 32n) | BigInt(low);
  gregorianTick = candidate > gregorianTick ? candidate : gregorianTick + 1n;
  return [Number(gregorianTick >> 32n), Number(gregorianTick & 0xffffffffn)];
}

export function v1_fields() {
  return [v1ClockSequence, v1Node];
}
