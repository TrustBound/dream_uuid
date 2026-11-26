// The JavaScript side of dream_uuid: random bits, clocks and the two
// counters that keep v7, v1 and v6 in order.
//
// Each counter is a BigInt at module level, so no value above 2^53 is ever
// a JavaScript number. JavaScript runs one call at a time in a realm, so
// the counters need no lock. Each worker has its own realm and its own
// counters.

function words(count) {
  const values = new Uint32Array(count);
  globalThis.crypto.getRandomValues(values);
  return values;
}

export function random_words() {
  const values = words(4);
  return [values[0], values[1], values[2], values[3]];
}
