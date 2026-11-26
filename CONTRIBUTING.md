# Contributing to dream_uuid

dream_uuid is the UUID type of the Dream packages. Other packages depend on it, so a change to the type is a change to all of them. Open an issue before you add a function, and name the package or the app that needs it.

## Run the tests

1. Run `gleam test`.
2. Make sure that the line coverage is 100%. The test main fails the run below 100%.
3. Run `gleam docs build --target javascript` to compile the package for JavaScript.

The tests are black-box tests with [dream_test](https://github.com/TrustBound/dream_test). Each test has the parts Arrange, Act and Assert, makes one assertion, and compares exact values. The tests run on the BEAM, and line coverage is measured on the BEAM only.

## Keep both targets exact

- No value above 2^53 can be a JavaScript number. Keep each integer in the arithmetic below 2^53, and write a large value in a test as a bit array of parts of 32 bits or less.
- Each function with an Erlang external needs a JavaScript external or a Gleam body.

## Write the docs

Every code block in the README, the guide, the doc comments and the release notes is a copy of a tested file. `gleam run -m dream_snippets` checks each block against its file.

1. Put the code in a file in `test/snippets`, and add a test for it to `test/dream_uuid/snippets_test.gleam`.
2. Put a heading directly above the block. End the heading with the "Tested snippet" badge, which links to the file at the release tag, for example `https://github.com/TrustBound/dream_uuid/blob/1.0.0/test/snippets/quick_start.gleam`. Add `#L4-L9` to the link for a part of a file.
3. In the README, add the guide badge after the tested snippet badge. It links to the section of the guide that shows the same code.
4. Give each fence a language.

## Before a commit

Run `make check`: the format check, the build, the tests, the docs build, the JavaScript build and the snippet check.

A commit message has the form `feat: <name>`, `fix: <name>` or `docs: <name>`, a blank line, and then the sections `Why This Change Was Made`, `What Was Changed` and `Note to Future Engineer`.
