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

## What is Dream UUID?

Dream UUID makes, reads and prints every kind of UUID in RFC 9562, on Erlang and on JavaScript. Give your rows time-ordered v7 IDs and they sort in the order you made them, across every process on the node, with nothing to start or supervise. It never refuses a UUID it's handed: the nil UUID, the max UUID and versions the standard doesn't define all come back with the same bytes.

## Features

### Make IDs

Every version in the standard, with the right one a call away. [Read more](https://github.com/TrustBound/dream_uuid/blob/main/docs/guides/using-dream-uuid.md#which-version-to-use).

| Feature                   | What you get                                                                  |
| ------------------------- | ----------------------------------------------------------------------------- |
| 🕒 **Time-ordered IDs**   | v7 IDs that sort in the order you made them, across every process on the node |
| 🎲 **Random IDs**         | v4 from the system's secure random source                                     |
| 🏷️ **Same name, same ID** | v3 and v5, with the four standard namespaces built in                         |
| 🧩 **Your own layout**    | v8 for custom bits, and v1 and v6 for systems that still use them             |

### Read and print IDs

Text in any case, the URN form, and errors that say what's wrong. [Read more](https://github.com/TrustBound/dream_uuid/blob/main/docs/guides/using-dream-uuid.md#parse-and-print).

| Feature             | What you get                                                           |
| ------------------- | ---------------------------------------------------------------------- |
| 🔤 **Any case**     | Reads uppercase, lowercase and mixed text, and prints lowercase        |
| 🔗 **URN form**     | Reads and prints `urn:uuid:` text                                      |
| 🧭 **Exact errors** | A parse error names the wrong length, or the character and where it is |
| 💾 **Every UUID**   | Any 16 bytes are a UUID, and they come back unchanged                  |

### Look inside an ID

The fields the standard defines, read straight from the bits. [Read more](https://github.com/TrustBound/dream_uuid/blob/main/docs/guides/using-dream-uuid.md#read-the-fields).

| Feature                   | What you get                                                    |
| ------------------------- | --------------------------------------------------------------- |
| ⏱️ **When it was made**   | The time of v1, v6 and v7 IDs, ready for `gleam/time`           |
| 🔍 **Version and layout** | The version and the variant of any UUID                         |
| 🛠️ **Built from fields**  | Make a UUID from its time, clock sequence, node or random parts |

### Runs anywhere

The same API wherever Gleam runs. [Read more](https://github.com/TrustBound/dream_uuid/blob/main/docs/guides/using-dream-uuid.md#erlang-and-javascript).

| Feature                      | What you get                                              |
| ---------------------------- | --------------------------------------------------------- |
| 🌐 **Erlang and JavaScript** | The same API on the BEAM, Node.js, Deno, Bun and browsers |
| 🤝 **Works with youid**      | Convert to and from youid's `Uuid` without losing a bit   |
| 📦 **No dependencies**       | The Gleam standard library and nothing else               |

## A Quick Example

### Make an ID and read one <a href="https://github.com/TrustBound/dream_uuid/blob/1.0.0/test/snippets/quick_start.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_uuid/blob/1.0.0/docs/guides/using-dream-uuid.md#make-an-id-and-read-one-"><img align="right" alt="Guide: Using Dream UUID" title="Guide: Using Dream UUID" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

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

**Run this:** `new_id()` → a lowercase v7 ID such as `"019378a2-5c1e-7d3b-9f20-4a6e8c1b2d3f"`, and the next call sorts after it.

## Installation

```sh
gleam add dream_uuid
```

## Guides

- [Using Dream UUID](https://github.com/TrustBound/dream_uuid/blob/main/docs/guides/using-dream-uuid.md): which version to use, the text forms, the fields, how v7 keeps its order, `gleam/time`, youid and PostgreSQL

## Requirements

- Gleam 1.19.2 or newer.
- On Erlang, the `crypto` application, which Dream UUID lists in `extra_applications`.
- On JavaScript, `globalThis.crypto.getRandomValues`: Node.js 19 or newer, Deno, Bun or a browser.
- The tests run on the BEAM, because Dream Test runs on Erlang only for now. CI also compiles the package for JavaScript.

## About Dream

[Dream](https://github.com/TrustBound/dream) is a collection of Gleam packages for building production web applications. Each package implements its standards completely, shares the same naming and style as the others, and is fully tested. TrustBound builds Dream for its own production systems and shares it in the hope that it helps yours.

Dream UUID works on its own. You don't need the rest of Dream to use it.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
