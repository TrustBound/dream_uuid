<div align="center">
  <img src="https://raw.githubusercontent.com/TrustBound/dream/main/ricky_and_lucy.png" alt="Ricky Moony and Lucy, a moon shaped mascot for Dream with the star shaped mascot for Gleam, each with cute cartoon eyes and a smile" width="200">

<b>Comprehensive UUID library for Gleam</b>

</div>

<br />

<div align="center">
  <a href="https://hex.pm/packages/dream_uuid"><img src="https://img.shields.io/hexpm/v/dream_uuid" alt="Hex Package"></a>
  <a href="https://github.com/TrustBound/dream_uuid/releases"><img src="https://img.shields.io/github/v/release/TrustBound/dream_uuid?label=Release" alt="Latest Release"></a>
  <a href="https://hexdocs.pm/dream_uuid"><img src="https://img.shields.io/badge/hex-docs-lightgreen.svg" alt="HexDocs"></a>
  <a href="https://github.com/TrustBound/dream_uuid/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/TrustBound/dream_uuid/badges/coverage.json" alt="Coverage"></a>
  <a href="https://github.com/TrustBound/dream_uuid/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://gleam.run"><img src="https://img.shields.io/badge/gleam-%E2%9C%A8-ffaff3" alt="Gleam"></a>
</div>

<br />

# dream_uuid

dream_uuid is a UUID library for Gleam, on Erlang and on JavaScript. It makes, reads and prints UUIDs of every version in RFC 9562, and reads the time, the clock sequence and the node back out of the versions that hold them. It accepts every UUID, including the nil and max UUIDs and versions the standard does not define, so your app can read any ID it is given.

dream_uuid depends only on the Gleam standard library.

## Features

- ✅ v1, v3, v4, v5, v6, v7 and v8, and the four namespaces of the RFC
- ✅ v7 in strict order for all processes of a BEAM node, with no process to start (method 3 of RFC 9562 section 6.2)
- ✅ Each 16-byte value is a valid `Uuid`. `from_bit_array` examines only the size
- ✅ The canonical text form in any case, and the URN form, with exact parse errors
- ✅ The version, the variant, the time, the clock sequence and the node of a UUID
- ✅ Erlang and JavaScript. No value above 2^53 is ever a JavaScript number
- ✅ No dependencies other than `gleam_stdlib`

## Installation

```sh
gleam add dream_uuid
```

## Quick Start

Make a v7 ID, and read an ID from text:

### Make an ID and read one <a href="https://github.com/TrustBound/dream_uuid/blob/1.0.0/test/snippets/quick_start.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_uuid/blob/1.0.0/docs/guides/using-dream-uuid.md#make-an-id-and-read-one-"><img align="right" alt="Guide: Using dream_uuid" title="Guide: Using dream_uuid" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```gleam
import dream_uuid.{type ParseError, type Uuid, from_string, to_string, v7}

/// A new ID for a row, as text. Each new ID sorts after the one before it.
pub fn new_id() -> String {
  v7() |> to_string
}

/// The ID in a request path, or why the text is not a UUID.
pub fn read_id(text: String) -> Result(Uuid, ParseError) {
  from_string(text)
}
```

A parse error tells what is wrong with the text:

### Explain a parse error <a href="https://github.com/TrustBound/dream_uuid/blob/1.0.0/test/snippets/parse_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_uuid/blob/1.0.0/docs/guides/using-dream-uuid.md#explain-a-parse-error-"><img align="right" alt="Guide: Using dream_uuid" title="Guide: Using dream_uuid" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```gleam
import dream_uuid.{
  type ParseError, InvalidCharacter, MissingUrnPrefix, WrongLength,
}
import gleam/int.{to_string}

/// A message for a developer about text that is not a UUID.
pub fn explain(error: ParseError) -> String {
  case error {
    WrongLength(length:) ->
      "a UUID has 36 characters, and this text has " <> to_string(length)
    InvalidCharacter(position:, character:) ->
      "the character "
      <> character
      <> " at position "
      <> to_string(position)
      <> " is not permitted"
    MissingUrnPrefix -> "a URN starts with urn:uuid:"
  }
}
```

## Guides

- [Using dream_uuid](https://github.com/TrustBound/dream_uuid/blob/main/docs/guides/using-dream-uuid.md): which version to use, the text forms, the fixed values, the fields, how v7 keeps its order, `gleam/time`, youid and PostgreSQL

## Erlang and JavaScript

dream_uuid runs on Erlang and on JavaScript. The tests use dream_test, which runs on the Erlang target only for now, so the tests run on the BEAM only. Line coverage is measured on the BEAM only. CI compiles the package for JavaScript. When dream_test supports JavaScript, the same tests also run on JavaScript.

## Requirements

- Gleam 1.19.2 or newer.
- On Erlang, the `crypto` application. dream_uuid lists it in `extra_applications`.
- On JavaScript, `globalThis.crypto.getRandomValues`: Node.js 19 or newer, Deno, Bun or a browser.

## About Dream

[Dream](https://github.com/TrustBound/dream) is a collection of Gleam packages for building production web applications. Each package implements its standards completely, shares the same naming and style as the others, and is fully tested. TrustBound builds Dream for its own production systems and shares it in the hope that it helps yours.

dream_uuid works on its own. You don't need the rest of Dream to use it.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
