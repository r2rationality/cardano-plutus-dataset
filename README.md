# Status
> ⚠️ **Warning**
>
> This dataset is a work in progress. It is incomplete and may contain errors.
>
> It has been shared publicly to accelerate the development of more comprehensive tests for alternative Cardano node implementations.
>
> If you encounter any problems, please open a GitHub issue.

# Cardano Plutus dataset

This dataset extends the [original UPLC conformance archive](https://pub-2239d82d9a074482b2eb2c886191cb4e.r2.dev/uplc-conformance.tar.zst)
with 270 manual cases. It includes all 1,064 original UPLC programs and the six original cost models.

The archive pairs [constr-07](protocol-version-11/v3/term/constr/constr-07/constr-07.uplc)
with a different Flat program. The UPLC tag `-5` is invalid and has no unsigned Flat encoding.
[wrapped-tag](protocol-version-11/v3/term/constr/wrapped-tag/wrapped-tag.flat) keeps the original
Flat bytes with matching UPLC. Its valid tag `18446744073709551611` allows evaluation to reach `(error)`.

## CI expectations

[expectations.json](expectations.json) lists the cases CI runs. It combines the
[PRAGMA expectations](https://github.com/pragma-org/node-diversity-conformance/blob/main/scenarios/uplc-conformance/expectations.json)
for the original programs with the outcomes and budgets of the manual cases.
Add an entry for each new case and Plutus version, including the protocol version.

A case has a `.uplc` file, a `.flat` file, or both with the same base name. A `.flat` file
contains raw Flat bytes written in hexadecimal. The runner compares the generic and optimized
decoders for every supplied input and also compares representations when both are present.
For UPLC-only cases it generates Flat when possible. Flat-only cases use the supplied
bytes directly. Both formats share one expected result and budget in `expectations.json`.

For seven V3 `dropList` cases under protocol 11, CI uses PRAGMA's `out of budget` result
and a null budget. The seven `.flat.expected` files agree with that limit. The original
`.uplc.expected` and `.budget` files are preserved as imported, including unrestricted results.

For V2 at protocols 7 and 8, the tests use the 175 V2 parameters from
[the February 2023 snapshot](https://github.com/r2rationality/turbocardano/blob/main/etc/plutus/2023-02-14.json).
V3 at protocol 9 uses the [Conway genesis model](https://github.com/r2rationality/turbocardano/blob/main/etc/mainnet/conway-genesis.json).
At protocol 12, V1–V3 reuse the protocol 11 models to isolate the semantics change.
V4 uses the [Dijkstra genesis model](https://github.com/r2rationality/turbocardano/blob/main/etc/dijkstra/dijkstra-genesis.json).

## Specification checks

The [Plutus Core specification](https://plutus.cardano.intersectmbo.org/resources/plutus-core-spec.pdf)
defines the argument types even for unused arguments and empty lists. Seventeen protocol 11
V3 cases check argument types. Each expects evaluation failure.

| Builtins | Cases | What may go wrong |
| --- | ---: | --- |
| `mkNilData`, `mkNilPairData`, `trace` | 3 | The unit argument is ignored or the message is logged without checking its type. |
| `constrData`, `listData`, `mapData` | 5 | An empty list skips validation of the Data element type or either side of a pair. |
| `writeBits` | 1 | Empty boolean indices are accepted as an empty list of integers. |
| `bls12_381_G1_multiScalarMul`, `bls12_381_G2_multiScalarMul` | 8 | Empty lists skip checks for integer scalars and points in the required group. |

The original 24 manual V3 parser cases at protocol 11 include explicit `.flat` and `.flat.expected`
files. Twenty-one pair malformed UPLC and Flat inputs that should both fail to decode.
The `empty-input` case uses two zero-byte files. Three valid cases split a bytestring,
a UTF-8 character or CBOR Data across chunks and give the canonical encoding as the result.

The additional parser cases distinguish raw Flat decoding from UPLC text parsing.
The Flat integer in `unterminated-varint` has 20,000 bytes of program input with no terminating
group. The Data cases check the 64-byte limit per CBOR chunk, both sides of the Word64 index
limit and the two-item payload required by tag 102.

The UPLC comment cases preserve a bare carriage return and a final comment without a newline.
The Unicode cases include independently encoded Flat strings for replacement characters and
supplementary code points. `escape-and-question-mark` checks the text parser extensions
`\e` and `\?` against the bytes `1b3f`. The grammar leaves the details of literal syntax open.

The protocol 10 `serialiseData` cases construct out-of-range tags at evaluation time.
The protocol 12 Data case tests use Core 1.2.0 and include a Core 1.1.0 rejection control.
The two `across-checkpoint` programs check exact CPU and memory charges when an application
or a force crosses the evaluator's 200-step accounting boundary.

## Differences between the specification and Haskell

The following 16 Plutus V3 scenarios follow the [Plutus Core specification](https://plutus.cardano.intersectmbo.org/resources/plutus-core-spec.pdf).
The comparisons use the [specification and Haskell source at `7272e4c`](https://github.com/IntersectMBO/plutus/tree/7272e4c7e375d557a9622950ef497148a4ee67f6),
the tip of `master` on 2026-12-15. The Haskell outcomes below are derived from source inspection.
Decoder acceptance describes the individual program or constant, without a transaction or ledger arguments.

### UPLC names

[leading-underscore](protocol-version-11/v3/term/parser/leading-underscore/leading-underscore.uplc) binds `_x`. [quoted-name](protocol-version-11/v3/term/parser/quoted-name/quoted-name.uplc) surrounds both occurrences of `x` with backticks.
Each program would be the identity function if accepted. The [lexical grammar][names] requires an ASCII
letter first and has no quoting syntax, so both expect `parse/decode error`. Haskell permits an
[initial underscore][identifier] and has a separate [quoted name parser][quoted].

### Variable indices and scope

[zero-index](protocol-version-11/v3/term/lam/zero-index/zero-index.flat) uses `010000200001`, a lambda with variable index zero.
Changing that index to one gives the identity function, `010000200101`.
The [Flat variable decoder][index] requires a positive index. Haskell [reads a Word64][word]
and rejects zero in [scope checking][scope]. As with the original [top-level variable](protocol-version-11/v3/term/var/var.flat),
the runner reports `evaluation failure` for a scope error. That label alone cannot distinguish the rejection stage.

The [closed-term rule][closed] applies to the [whole program before execution][phase].
These two inputs use index one at depth zero. Each has an equivalent UPLC file with the free name `x`.

| Input | Protocol 11 | Protocol 12 | Why evaluation alone can miss the error |
| --- | --- | --- | --- |
| `case` | [Flat](protocol-version-11/v3/term/case/free-unselected-branch/free-unselected-branch.flat) | [Flat](protocol-version-12/v3/term/case/free-unselected-branch/free-unselected-branch.flat) | Constructor 0 selects the unit branch. The other branch contains `x`. |
| `constr` | [Flat](protocol-version-11/v3/term/constr/free-delayed-field/free-delayed-field.flat) | [Flat](protocol-version-12/v3/term/constr/free-delayed-field/free-delayed-field.flat) | The field delays `x` and the enclosing function ignores the constructor and returns unit. |

All four expect `evaluation failure`. For the supplied Flat programs, Haskell [skips both nodes][scope]
in its [pre-Dijkstra scope check][mode], so neither free variable is reached during evaluation.
[Dijkstra starts at protocol 12][version], where the full check rejects both. The protocol 12 copies
keep the bytes and Core version 1.1.0 unchanged to isolate this difference.

### Flat padding and BLS constants

- [excess-padding](protocol-version-11/v3/builtin/parser/bytestring/excess-padding/excess-padding.flat) replaces `01000048810001` with `0100004880010001` inside an empty bytestring constant.
  [excess-final-padding](protocol-version-11/v3/term/parser/excess-final-padding/excess-final-padding.flat) replaces `0100004981` with `010000498001` at the end of a unit program.
  Both add eight zero bits before the terminating one. The [padding rule][pad] permits one to eight bits,
  and [final padding][end] must exhaust the input. Haskell [scans for the first one][filler] inside a bytestring
  and uses a [recursive filler][post] at the [end of a program][finish]. Both longer forms can therefore decode.
- [empty-list-g1](protocol-version-11/v3/builtin/parser/constant-type/empty-list-g1/empty-list-g1.flat), [empty-list-g2](protocol-version-11/v3/builtin/parser/constant-type/empty-list-g2/empty-list-g2.flat) and [empty-list-ml-result](protocol-version-11/v3/builtin/parser/constant-type/empty-list-ml-result/empty-list-ml-result.flat) use type tags 9, 10 and 11.
  The [Flat specification][bls] rejects each tag even inside an empty list. Haskell [recognizes the tags][tags]
  and [builds a list decoder][list]. An [empty list][empty] never calls the [element decoder][g1] that would fail.

All five expect `parse/decode error`. The inputs are Flat-only so a textual parser cannot mask the result.

### CBOR inside Flat Data constants

The hex below is the CBOR payload of each [Flat Data constant][payload]. The linked inputs include
the complete Flat framing. The [Data decoder rules][data] and [Haskell implementation][hsdata]
differ on the first three inputs. The fourth is a positive control.

| Input | CBOR | Expected outcome | Haskell decoder |
| --- | --- | --- | --- |
| [indefinite-map](protocol-version-11/v3/builtin/parser/data/indefinite-map/indefinite-map.flat) | `bf0001ff` | Reject the indefinite map containing the pair 0 → 1. | `decodeMapLenOrIndef` accepts it. |
| [indefinite-constructor-pair](protocol-version-11/v3/builtin/parser/data/indefinite-constructor-pair/indefinite-constructor-pair.flat) | `d8669f0080ff` | Reject the indefinite outer array under tag 102. It must declare length two. | Accepts an indefinite array with exactly two items. |
| [bignum-constructor-index](protocol-version-11/v3/builtin/parser/data/bignum-constructor-index/bignum-constructor-index.flat) | `d86682c2410780` | Accept `Constr 7 []`. The [integer decoder][integer] permits tag 2 and 7 fits in Word64. | `decodeWord64` rejects the bignum representation. |
| [indefinite-constructor-fields](protocol-version-11/v3/builtin/parser/data/indefinite-constructor-fields/indefinite-constructor-fields.flat) | `d86682009fff` | Accept `Constr 0 []`. Only the inner field list is indefinite. | Accepts it. |

The two successful cases each evaluate one constant. Their `.flat.expected` files use the
[specified encoder][encoding] with compact constructor tags and indefinite empty fields
(`d905009fff` and `d8799fff`). Definite empty fields (`80`) decode to the same values.
The runner compares decoded terms, so these checks do not require byte-identical output.

## Manually added cases

Each link opens the UPLC input when available or the Flat input for Flat-only cases.
The same directory contains the matching `.uplc.expected` or `.flat.expected` file and a `.budget` file.
The manual outcomes and budgets are derived expectations awaiting verification with a reference evaluator.

### Protocol 7 · Plutus V2

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/serialiseData` | [delayed-builtin](protocol-version-7/v2/builtin/semantics/serialiseData/delayed-builtin/delayed-builtin.uplc) | Success |
| `builtin/semantics/verifyEcdsaSecp256k1Signature` | [delayed-builtin](protocol-version-7/v2/builtin/semantics/verifyEcdsaSecp256k1Signature/delayed-builtin/delayed-builtin.uplc) | parse/decode error |

### Protocol 8 · Plutus V2

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/integerToByteString` | [delayed-builtin](protocol-version-8/v2/builtin/semantics/integerToByteString/delayed-builtin/delayed-builtin.uplc) | parse/decode error |
| `builtin/semantics/verifyEcdsaSecp256k1Signature` | [delayed-builtin](protocol-version-8/v2/builtin/semantics/verifyEcdsaSecp256k1Signature/delayed-builtin/delayed-builtin.uplc) | Success |

### Protocol 9 · Plutus V3

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/andByteString` | [delayed-builtin](protocol-version-9/v3/builtin/semantics/andByteString/delayed-builtin/delayed-builtin.uplc) | parse/decode error |
| `builtin/semantics/integerToByteString` | [delayed-builtin](protocol-version-9/v3/builtin/semantics/integerToByteString/delayed-builtin/delayed-builtin.uplc) | Success |

### Protocol 10 · Plutus V1

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/consByteString` | [wrapped-byte](protocol-version-10/v1/builtin/semantics/consByteString/wrapped-byte/wrapped-byte.uplc) | Success |
| `builtin/semantics/serialiseData` | [constructor-zero](protocol-version-10/v1/builtin/semantics/serialiseData/constructor-zero/constructor-zero.uplc) | parse/decode error |

### Protocol 10 · Plutus V2

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/byteStringToInteger/little-endian` | [v2-little-endian](protocol-version-10/v2/builtin/semantics/byteStringToInteger/little-endian/v2-little-endian/v2-little-endian.uplc) | Success |
| `builtin/semantics/integerToByteString/big-endian/bounded` | [v2-padded](protocol-version-10/v2/builtin/semantics/integerToByteString/big-endian/bounded/v2-padded/v2-padded.uplc) | Success |
| `builtin/semantics/keccak_256` | [v2-keccak](protocol-version-10/v2/builtin/semantics/keccak_256/v2-keccak/v2-keccak.uplc) | parse/decode error |
| `builtin/semantics/serialiseData` | [constructor-zero](protocol-version-10/v2/builtin/semantics/serialiseData/constructor-zero/constructor-zero.uplc) | Success |

### Protocol 10 · Plutus V3

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/constant/array` | [array-type](protocol-version-10/v3/builtin/constant/array/array-type/array-type.uplc) | parse/decode error |
| `builtin/constant/list` | [nested-batch-six](protocol-version-10/v3/builtin/constant/list/nested-batch-six/nested-batch-six.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [header-33](protocol-version-10/v3/builtin/parser/constant-type/header-33/header-33.uplc) | Success |
| `builtin/parser/value` | [value-type](protocol-version-10/v3/builtin/parser/value/value-type/value-type.uplc) | parse/decode error |
| `builtin/semantics/andByteString` | [delayed-builtin](protocol-version-10/v3/builtin/semantics/andByteString/delayed-builtin/delayed-builtin.uplc) | Success |
| `builtin/semantics/expModInteger` | [delayed-builtin](protocol-version-10/v3/builtin/semantics/expModInteger/delayed-builtin/delayed-builtin.uplc) | parse/decode error |
| `builtin/semantics/indexByteString` | [one-byte-over-limit](protocol-version-10/v3/builtin/semantics/indexByteString/one-byte-over-limit/one-byte-over-limit.uplc) | Success |
| `builtin/semantics/serialiseData` | [negative-constructor](protocol-version-10/v3/builtin/semantics/serialiseData/negative-constructor/negative-constructor.uplc) | Success |
| `builtin/semantics/serialiseData` | [oversized-constructor](protocol-version-10/v3/builtin/semantics/serialiseData/oversized-constructor/oversized-constructor.uplc) | Success |
| `term/constr` | [fields-1025](protocol-version-10/v3/term/constr/fields-1025/fields-1025.uplc) | Success |

### Protocol 11 · Plutus V1

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/consByteString` | [wrapped-byte](protocol-version-11/v1/builtin/semantics/consByteString/wrapped-byte/wrapped-byte.uplc) | Success |
| `builtin/semantics/serialiseData` | [constructor-zero](protocol-version-11/v1/builtin/semantics/serialiseData/constructor-zero/constructor-zero.uplc) | Success |

### Protocol 11 · Plutus V2

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/consByteString` | [in-range-byte](protocol-version-11/v2/builtin/semantics/consByteString/in-range-byte/in-range-byte.uplc) | Success |
| `builtin/semantics/keccak_256` | [v2-keccak](protocol-version-11/v2/builtin/semantics/keccak_256/v2-keccak/v2-keccak.uplc) | Success |

### Protocol 11 · Plutus V3

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/constant/array` | [array-type](protocol-version-11/v3/builtin/constant/array/array-type/array-type.uplc) | Success |
| `builtin/constant/list` | [nested-batch-six](protocol-version-11/v3/builtin/constant/list/nested-batch-six/nested-batch-six.uplc) | Success |
| `builtin/parser/bytestring` | [excess-padding](protocol-version-11/v3/builtin/parser/bytestring/excess-padding/excess-padding.flat) | parse/decode error |
| `builtin/parser/bytestring` | [misaligned-padding](protocol-version-11/v3/builtin/parser/bytestring/misaligned-padding/misaligned-padding.flat) | parse/decode error |
| `builtin/parser/bytestring` | [missing-length](protocol-version-11/v3/builtin/parser/bytestring/missing-length/missing-length.uplc) | parse/decode error |
| `builtin/parser/bytestring` | [missing-terminator](protocol-version-11/v3/builtin/parser/bytestring/missing-terminator/missing-terminator.uplc) | parse/decode error |
| `builtin/parser/bytestring` | [missing-value](protocol-version-11/v3/builtin/parser/bytestring/missing-value/missing-value.uplc) | parse/decode error |
| `builtin/parser/bytestring` | [split-chunks](protocol-version-11/v3/builtin/parser/bytestring/split-chunks/split-chunks.uplc) | Success |
| `builtin/parser/bytestring` | [truncated-byte](protocol-version-11/v3/builtin/parser/bytestring/truncated-byte/truncated-byte.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [applied-integer](protocol-version-11/v3/builtin/parser/constant-type/applied-integer/applied-integer.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [bare-array](protocol-version-11/v3/builtin/parser/constant-type/bare-array/bare-array.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [bare-list](protocol-version-11/v3/builtin/parser/constant-type/bare-list/bare-list.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [bare-pair](protocol-version-11/v3/builtin/parser/constant-type/bare-pair/bare-pair.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [data](protocol-version-11/v3/builtin/parser/constant-type/data/data.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [double-applied-list](protocol-version-11/v3/builtin/parser/constant-type/double-applied-list/double-applied-list.flat) | parse/decode error |
| `builtin/parser/constant-type` | [empty-list-g1](protocol-version-11/v3/builtin/parser/constant-type/empty-list-g1/empty-list-g1.flat) | parse/decode error |
| `builtin/parser/constant-type` | [empty-list-g2](protocol-version-11/v3/builtin/parser/constant-type/empty-list-g2/empty-list-g2.flat) | parse/decode error |
| `builtin/parser/constant-type` | [empty-list-ml-result](protocol-version-11/v3/builtin/parser/constant-type/empty-list-ml-result/empty-list-ml-result.flat) | parse/decode error |
| `builtin/parser/constant-type` | [header-31](protocol-version-11/v3/builtin/parser/constant-type/header-31/header-31.uplc) | Success |
| `builtin/parser/constant-type` | [header-33](protocol-version-11/v3/builtin/parser/constant-type/header-33/header-33.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [integer](protocol-version-11/v3/builtin/parser/constant-type/integer/integer.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [list-without-element-type](protocol-version-11/v3/builtin/parser/constant-type/list-without-element-type/list-without-element-type.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [missing-type-constructor](protocol-version-11/v3/builtin/parser/constant-type/missing-type-constructor/missing-type-constructor.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [missing-type](protocol-version-11/v3/builtin/parser/constant-type/missing-type/missing-type.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [pair-missing-application](protocol-version-11/v3/builtin/parser/constant-type/pair-missing-application/pair-missing-application.flat) | parse/decode error |
| `builtin/parser/constant-type` | [pair-without-second-type](protocol-version-11/v3/builtin/parser/constant-type/pair-without-second-type/pair-without-second-type.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [reserved-type](protocol-version-11/v3/builtin/parser/constant-type/reserved-type/reserved-type.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [string](protocol-version-11/v3/builtin/parser/constant-type/string/string.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [surplus-type-tag](protocol-version-11/v3/builtin/parser/constant-type/surplus-type-tag/surplus-type-tag.flat) | parse/decode error |
| `builtin/parser/constant-type` | [unit](protocol-version-11/v3/builtin/parser/constant-type/unit/unit.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [unsupported-application](protocol-version-11/v3/builtin/parser/constant-type/unsupported-application/unsupported-application.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [value](protocol-version-11/v3/builtin/parser/constant-type/value/value.uplc) | parse/decode error |
| `builtin/parser/data` | [bignum-chunk-65](protocol-version-11/v3/builtin/parser/data/bignum-chunk-65/bignum-chunk-65.flat) | parse/decode error |
| `builtin/parser/data` | [bignum-constructor-index](protocol-version-11/v3/builtin/parser/data/bignum-constructor-index/bignum-constructor-index.uplc) | Success |
| `builtin/parser/data` | [boolean-payload](protocol-version-11/v3/builtin/parser/data/boolean-payload/boolean-payload.uplc) | parse/decode error |
| `builtin/parser/data` | [bytes](protocol-version-11/v3/builtin/parser/data/bytes/bytes.uplc) | parse/decode error |
| `builtin/parser/data` | [bytes-64](protocol-version-11/v3/builtin/parser/data/bytes-64/bytes-64.uplc) | Success |
| `builtin/parser/data` | [bytes-65](protocol-version-11/v3/builtin/parser/data/bytes-65/bytes-65.flat) | parse/decode error |
| `builtin/parser/data` | [chunk-65](protocol-version-11/v3/builtin/parser/data/chunk-65/chunk-65.flat) | parse/decode error |
| `builtin/parser/data` | [constructor](protocol-version-11/v3/builtin/parser/data/constructor/constructor.uplc) | parse/decode error |
| `builtin/parser/data` | [constructor-fields-not-list](protocol-version-11/v3/builtin/parser/data/constructor-fields-not-list/constructor-fields-not-list.flat) | parse/decode error |
| `builtin/parser/data` | [constructor-index-chunked-overflow](protocol-version-11/v3/builtin/parser/data/constructor-index-chunked-overflow/constructor-index-chunked-overflow.flat) | parse/decode error |
| `builtin/parser/data` | [constructor-index-overflow](protocol-version-11/v3/builtin/parser/data/constructor-index-overflow/constructor-index-overflow.flat) | parse/decode error |
| `builtin/parser/data` | [constructor-pair-long](protocol-version-11/v3/builtin/parser/data/constructor-pair-long/constructor-pair-long.flat) | parse/decode error |
| `builtin/parser/data` | [constructor-pair-short](protocol-version-11/v3/builtin/parser/data/constructor-pair-short/constructor-pair-short.flat) | parse/decode error |
| `builtin/parser/data` | [constructor-tag-1279](protocol-version-11/v3/builtin/parser/data/constructor-tag-1279/constructor-tag-1279.flat) | parse/decode error |
| `builtin/parser/data` | [constructor-tag-1401](protocol-version-11/v3/builtin/parser/data/constructor-tag-1401/constructor-tag-1401.flat) | parse/decode error |
| `builtin/parser/data` | [empty-payload](protocol-version-11/v3/builtin/parser/data/empty-payload/empty-payload.uplc) | parse/decode error |
| `builtin/parser/data` | [indefinite-constructor-fields](protocol-version-11/v3/builtin/parser/data/indefinite-constructor-fields/indefinite-constructor-fields.flat) | Success |
| `builtin/parser/data` | [indefinite-constructor-pair](protocol-version-11/v3/builtin/parser/data/indefinite-constructor-pair/indefinite-constructor-pair.flat) | parse/decode error |
| `builtin/parser/data` | [indefinite-map](protocol-version-11/v3/builtin/parser/data/indefinite-map/indefinite-map.flat) | parse/decode error |
| `builtin/parser/data` | [integer](protocol-version-11/v3/builtin/parser/data/integer/integer.uplc) | parse/decode error |
| `builtin/parser/data` | [list](protocol-version-11/v3/builtin/parser/data/list/list.uplc) | parse/decode error |
| `builtin/parser/data` | [map](protocol-version-11/v3/builtin/parser/data/map/map.uplc) | parse/decode error |
| `builtin/parser/data` | [max-bignum-index](protocol-version-11/v3/builtin/parser/data/max-bignum-index/max-bignum-index.uplc) | Success |
| `builtin/parser/data` | [negative-bignum-chunk-65](protocol-version-11/v3/builtin/parser/data/negative-bignum-chunk-65/negative-bignum-chunk-65.flat) | parse/decode error |
| `builtin/parser/data` | [negative-bignum-index](protocol-version-11/v3/builtin/parser/data/negative-bignum-index/negative-bignum-index.flat) | parse/decode error |
| `builtin/parser/data` | [negative-constructor-index](protocol-version-11/v3/builtin/parser/data/negative-constructor-index/negative-constructor-index.flat) | parse/decode error |
| `builtin/parser/data` | [split-bytes-65](protocol-version-11/v3/builtin/parser/data/split-bytes-65/split-bytes-65.uplc) | Success |
| `builtin/parser/data` | [split-empty-list](protocol-version-11/v3/builtin/parser/data/split-empty-list/split-empty-list.uplc) | Success |
| `builtin/parser/data` | [unknown](protocol-version-11/v3/builtin/parser/data/unknown/unknown.uplc) | parse/decode error |
| `builtin/parser/data` | [unsupported-index-tag](protocol-version-11/v3/builtin/parser/data/unsupported-index-tag/unsupported-index-tag.flat) | parse/decode error |
| `builtin/parser/integer` | [explicit-plus](protocol-version-11/v3/builtin/parser/integer/explicit-plus/explicit-plus.uplc) | Success |
| `builtin/parser/integer` | [unterminated-varint](protocol-version-11/v3/builtin/parser/integer/unterminated-varint/unterminated-varint.flat) | parse/decode error |
| `builtin/parser/string` | [escape-above-unicode-limit](protocol-version-11/v3/builtin/parser/string/escape-above-unicode-limit/escape-above-unicode-limit.uplc) | parse/decode error |
| `builtin/parser/string` | [escape-and-question-mark](protocol-version-11/v3/builtin/parser/string/escape-and-question-mark/escape-and-question-mark.uplc) | Success |
| `builtin/parser/string` | [incomplete-utf8](protocol-version-11/v3/builtin/parser/string/incomplete-utf8/incomplete-utf8.flat) | parse/decode error |
| `builtin/parser/string` | [overlong-utf8](protocol-version-11/v3/builtin/parser/string/overlong-utf8/overlong-utf8.flat) | parse/decode error |
| `builtin/parser/string` | [split-utf8](protocol-version-11/v3/builtin/parser/string/split-utf8/split-utf8.uplc) | Success |
| `builtin/parser/string` | [supplementary-characters](protocol-version-11/v3/builtin/parser/string/supplementary-characters/supplementary-characters.uplc) | Success |
| `builtin/parser/string` | [surrogate-decimal](protocol-version-11/v3/builtin/parser/string/surrogate-decimal/surrogate-decimal.uplc) | Success |
| `builtin/parser/string` | [surrogate-hex-octal](protocol-version-11/v3/builtin/parser/string/surrogate-hex-octal/surrogate-hex-octal.uplc) | Success |
| `builtin/parser/string` | [surrogate-utf8](protocol-version-11/v3/builtin/parser/string/surrogate-utf8/surrogate-utf8.flat) | parse/decode error |
| `builtin/parser/string` | [truncated-escape-d](protocol-version-11/v3/builtin/parser/string/truncated-escape-d/truncated-escape-d.uplc) | parse/decode error |
| `builtin/parser/string` | [truncated-escape-de](protocol-version-11/v3/builtin/parser/string/truncated-escape-de/truncated-escape-de.uplc) | parse/decode error |
| `builtin/parser/string` | [utf8-above-unicode-limit](protocol-version-11/v3/builtin/parser/string/utf8-above-unicode-limit/utf8-above-unicode-limit.flat) | parse/decode error |
| `builtin/parser/value` | [value-type](protocol-version-11/v3/builtin/parser/value/value-type/value-type.uplc) | Success |
| `builtin/semantics/bData` | [non-bytestring](protocol-version-11/v3/builtin/semantics/bData/non-bytestring/non-bytestring.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G1_compress` | [non-point](protocol-version-11/v3/builtin/semantics/bls12_381_G1_compress/non-point/non-point.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G1_multiScalarMul` | [empty-bool-scalars](protocol-version-11/v3/builtin/semantics/bls12_381_G1_multiScalarMul/empty-bool-scalars/empty-bool-scalars.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G1_multiScalarMul` | [empty-non-point-list](protocol-version-11/v3/builtin/semantics/bls12_381_G1_multiScalarMul/empty-non-point-list/empty-non-point-list.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G1_multiScalarMul` | [empty-wrong-group](protocol-version-11/v3/builtin/semantics/bls12_381_G1_multiScalarMul/empty-wrong-group/empty-wrong-group.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G1_multiScalarMul` | [unused-non-point](protocol-version-11/v3/builtin/semantics/bls12_381_G1_multiScalarMul/unused-non-point/unused-non-point.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G2_compress` | [non-point](protocol-version-11/v3/builtin/semantics/bls12_381_G2_compress/non-point/non-point.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G2_multiScalarMul` | [empty-bool-scalars](protocol-version-11/v3/builtin/semantics/bls12_381_G2_multiScalarMul/empty-bool-scalars/empty-bool-scalars.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G2_multiScalarMul` | [empty-non-point-list](protocol-version-11/v3/builtin/semantics/bls12_381_G2_multiScalarMul/empty-non-point-list/empty-non-point-list.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G2_multiScalarMul` | [empty-wrong-group](protocol-version-11/v3/builtin/semantics/bls12_381_G2_multiScalarMul/empty-wrong-group/empty-wrong-group.uplc) | evaluation failure |
| `builtin/semantics/bls12_381_G2_multiScalarMul` | [unused-non-point](protocol-version-11/v3/builtin/semantics/bls12_381_G2_multiScalarMul/unused-non-point/unused-non-point.uplc) | evaluation failure |
| `builtin/semantics/chooseUnit` | [integer-instead-of-unit](protocol-version-11/v3/builtin/semantics/chooseUnit/integer-instead-of-unit/integer-instead-of-unit.uplc) | evaluation failure |
| `builtin/semantics/chooseUnit` | [non-unit](protocol-version-11/v3/builtin/semantics/chooseUnit/non-unit/non-unit.uplc) | evaluation failure |
| `builtin/semantics/consByteString` | [strict-byte](protocol-version-11/v3/builtin/semantics/consByteString/strict-byte/strict-byte.uplc) | evaluation failure |
| `builtin/semantics/constrData` | [empty-data-list](protocol-version-11/v3/builtin/semantics/constrData/empty-data-list/empty-data-list.uplc) | Success |
| `builtin/semantics/constrData` | [empty-integer-list](protocol-version-11/v3/builtin/semantics/constrData/empty-integer-list/empty-integer-list.uplc) | evaluation failure |
| `builtin/semantics/dropList` | [across-prepended-cell](protocol-version-11/v3/builtin/semantics/dropList/across-prepended-cell/across-prepended-cell.uplc) | Success |
| `builtin/semantics/encodeUtf8` | [control-escapes](protocol-version-11/v3/builtin/semantics/encodeUtf8/control-escapes/control-escapes.uplc) | Success |
| `builtin/semantics/encodeUtf8` | [decimal-escapes](protocol-version-11/v3/builtin/semantics/encodeUtf8/decimal-escapes/decimal-escapes.uplc) | Success |
| `builtin/semantics/expModInteger` | [base-max](protocol-version-11/v3/builtin/semantics/expModInteger/base-max/base-max.uplc) | Success |
| `builtin/semantics/expModInteger` | [base-min](protocol-version-11/v3/builtin/semantics/expModInteger/base-min/base-min.uplc) | Success |
| `builtin/semantics/expModInteger` | [base-overflow](protocol-version-11/v3/builtin/semantics/expModInteger/base-overflow/base-overflow.uplc) | evaluation failure |
| `builtin/semantics/expModInteger` | [base-underflow](protocol-version-11/v3/builtin/semantics/expModInteger/base-underflow/base-underflow.uplc) | evaluation failure |
| `builtin/semantics/expModInteger` | [delayed-builtin](protocol-version-11/v3/builtin/semantics/expModInteger/delayed-builtin/delayed-builtin.uplc) | Success |
| `builtin/semantics/expModInteger` | [exponent-max](protocol-version-11/v3/builtin/semantics/expModInteger/exponent-max/exponent-max.uplc) | Success |
| `builtin/semantics/expModInteger` | [exponent-min](protocol-version-11/v3/builtin/semantics/expModInteger/exponent-min/exponent-min.uplc) | Success |
| `builtin/semantics/expModInteger` | [exponent-overflow](protocol-version-11/v3/builtin/semantics/expModInteger/exponent-overflow/exponent-overflow.uplc) | evaluation failure |
| `builtin/semantics/expModInteger` | [exponent-underflow](protocol-version-11/v3/builtin/semantics/expModInteger/exponent-underflow/exponent-underflow.uplc) | evaluation failure |
| `builtin/semantics/expModInteger` | [modulus-max](protocol-version-11/v3/builtin/semantics/expModInteger/modulus-max/modulus-max.uplc) | Success |
| `builtin/semantics/expModInteger` | [modulus-overflow](protocol-version-11/v3/builtin/semantics/expModInteger/modulus-overflow/modulus-overflow.uplc) | evaluation failure |
| `builtin/semantics/fstPair` | [non-pair](protocol-version-11/v3/builtin/semantics/fstPair/non-pair/non-pair.uplc) | evaluation failure |
| `builtin/semantics/headList` | [prepended](protocol-version-11/v3/builtin/semantics/headList/prepended/prepended.uplc) | Success |
| `builtin/semantics/iData` | [non-integer](protocol-version-11/v3/builtin/semantics/iData/non-integer/non-integer.uplc) | evaluation failure |
| `builtin/semantics/indexByteString` | [last-byte-at-limit](protocol-version-11/v3/builtin/semantics/indexByteString/last-byte-at-limit/last-byte-at-limit.uplc) | Success |
| `builtin/semantics/indexByteString` | [one-byte-over-limit](protocol-version-11/v3/builtin/semantics/indexByteString/one-byte-over-limit/one-byte-over-limit.uplc) | evaluation failure |
| `builtin/semantics/integerToByteString/big-endian/bounded` | [width-exhausts-memory](protocol-version-11/v3/builtin/semantics/integerToByteString/big-endian/bounded/width-exhausts-memory/width-exhausts-memory.uplc) | out of budget |
| `builtin/semantics/integerToByteString/big-endian/bounded` | [width-saturates-cost](protocol-version-11/v3/builtin/semantics/integerToByteString/big-endian/bounded/width-saturates-cost/width-saturates-cost.uplc) | out of budget |
| `builtin/semantics/integerToByteString/big-endian/bounded` | [width-under-memory-budget](protocol-version-11/v3/builtin/semantics/integerToByteString/big-endian/bounded/width-under-memory-budget/width-under-memory-budget.uplc) | evaluation failure |
| `builtin/semantics/listData` | [empty-data-list](protocol-version-11/v3/builtin/semantics/listData/empty-data-list/empty-data-list.uplc) | Success |
| `builtin/semantics/listData` | [empty-integer-list](protocol-version-11/v3/builtin/semantics/listData/empty-integer-list/empty-integer-list.uplc) | evaluation failure |
| `builtin/semantics/listToArray` | [prepend-to-slice](protocol-version-11/v3/builtin/semantics/listToArray/prepend-to-slice/prepend-to-slice.uplc) | Success |
| `builtin/semantics/lookupCoin` | [absent-currency](protocol-version-11/v3/builtin/semantics/lookupCoin/absent-currency/absent-currency.uplc) | Success |
| `builtin/semantics/mapData` | [empty-data-list](protocol-version-11/v3/builtin/semantics/mapData/empty-data-list/empty-data-list.uplc) | evaluation failure |
| `builtin/semantics/mapData` | [empty-data-pairs](protocol-version-11/v3/builtin/semantics/mapData/empty-data-pairs/empty-data-pairs.uplc) | Success |
| `builtin/semantics/mapData` | [empty-mixed-pairs](protocol-version-11/v3/builtin/semantics/mapData/empty-mixed-pairs/empty-mixed-pairs.uplc) | evaluation failure |
| `builtin/semantics/mapData` | [empty-non-data-key](protocol-version-11/v3/builtin/semantics/mapData/empty-non-data-key/empty-non-data-key.uplc) | evaluation failure |
| `builtin/semantics/mkCons` | [list-of-arrays](protocol-version-11/v3/builtin/semantics/mkCons/list-of-arrays/list-of-arrays.uplc) | Success |
| `builtin/semantics/mkCons` | [list-of-lists](protocol-version-11/v3/builtin/semantics/mkCons/list-of-lists/list-of-lists.uplc) | Success |
| `builtin/semantics/mkCons` | [list-of-values](protocol-version-11/v3/builtin/semantics/mkCons/list-of-values/list-of-values.uplc) | Success |
| `builtin/semantics/mkCons` | [nested-type-mismatch](protocol-version-11/v3/builtin/semantics/mkCons/nested-type-mismatch/nested-type-mismatch.uplc) | evaluation failure |
| `builtin/semantics/mkCons` | [prepend-to-slice](protocol-version-11/v3/builtin/semantics/mkCons/prepend-to-slice/prepend-to-slice.uplc) | Success |
| `builtin/semantics/mkCons` | [string-and-bytes](protocol-version-11/v3/builtin/semantics/mkCons/string-and-bytes/string-and-bytes.uplc) | Success |
| `builtin/semantics/mkCons` | [unit-and-bool](protocol-version-11/v3/builtin/semantics/mkCons/unit-and-bool/unit-and-bool.uplc) | Success |
| `builtin/semantics/mkNilData` | [non-unit](protocol-version-11/v3/builtin/semantics/mkNilData/non-unit/non-unit.uplc) | evaluation failure |
| `builtin/semantics/mkNilPairData` | [non-unit](protocol-version-11/v3/builtin/semantics/mkNilPairData/non-unit/non-unit.uplc) | evaluation failure |
| `builtin/semantics/mkPairData` | [non-data-first](protocol-version-11/v3/builtin/semantics/mkPairData/non-data-first/non-data-first.uplc) | evaluation failure |
| `builtin/semantics/mkPairData` | [non-data-second](protocol-version-11/v3/builtin/semantics/mkPairData/non-data-second/non-data-second.uplc) | evaluation failure |
| `builtin/semantics/serialiseData` | [bytes-64](protocol-version-11/v3/builtin/semantics/serialiseData/bytes-64/bytes-64.uplc) | Success |
| `builtin/semantics/serialiseData` | [bytes-65](protocol-version-11/v3/builtin/semantics/serialiseData/bytes-65/bytes-65.uplc) | Success |
| `builtin/semantics/serialiseData` | [constructor-127](protocol-version-11/v3/builtin/semantics/serialiseData/constructor-127/constructor-127.uplc) | Success |
| `builtin/semantics/serialiseData` | [constructor-128](protocol-version-11/v3/builtin/semantics/serialiseData/constructor-128/constructor-128.uplc) | Success |
| `builtin/semantics/serialiseData` | [constructor-6](protocol-version-11/v3/builtin/semantics/serialiseData/constructor-6/constructor-6.uplc) | Success |
| `builtin/semantics/serialiseData` | [constructor-7](protocol-version-11/v3/builtin/semantics/serialiseData/constructor-7/constructor-7.uplc) | Success |
| `builtin/semantics/serialiseData` | [constructor-uint64-max](protocol-version-11/v3/builtin/semantics/serialiseData/constructor-uint64-max/constructor-uint64-max.uplc) | Success |
| `builtin/semantics/serialiseData` | [function-instead-of-data](protocol-version-11/v3/builtin/semantics/serialiseData/function-instead-of-data/function-instead-of-data.uplc) | evaluation failure |
| `builtin/semantics/serialiseData` | [integer-width](protocol-version-11/v3/builtin/semantics/serialiseData/integer-width/integer-width.uplc) | Success |
| `builtin/semantics/serialiseData` | [map-order-and-repeated-key](protocol-version-11/v3/builtin/semantics/serialiseData/map-order-and-repeated-key/map-order-and-repeated-key.uplc) | Success |
| `builtin/semantics/serialiseData` | [negative-bignum-65-bytes](protocol-version-11/v3/builtin/semantics/serialiseData/negative-bignum-65-bytes/negative-bignum-65-bytes.uplc) | Success |
| `builtin/semantics/serialiseData` | [pair-instead-of-data](protocol-version-11/v3/builtin/semantics/serialiseData/pair-instead-of-data/pair-instead-of-data.uplc) | evaluation failure |
| `builtin/semantics/sliceByteString` | [negative-length](protocol-version-11/v3/builtin/semantics/sliceByteString/negative-length/negative-length.uplc) | Success |
| `builtin/semantics/sndPair` | [non-pair](protocol-version-11/v3/builtin/semantics/sndPair/non-pair/non-pair.uplc) | evaluation failure |
| `builtin/semantics/tailList` | [drop-prepended-head](protocol-version-11/v3/builtin/semantics/tailList/drop-prepended-head/drop-prepended-head.uplc) | Success |
| `builtin/semantics/tailList` | [head-after-tail](protocol-version-11/v3/builtin/semantics/tailList/head-after-tail/head-after-tail.uplc) | Success |
| `builtin/semantics/tailList` | [singleton](protocol-version-11/v3/builtin/semantics/tailList/singleton/singleton.uplc) | Success |
| `builtin/semantics/tailList` | [slice-of-slice](protocol-version-11/v3/builtin/semantics/tailList/slice-of-slice/slice-of-slice.uplc) | Success |
| `builtin/semantics/trace` | [non-string](protocol-version-11/v3/builtin/semantics/trace/non-string/non-string.uplc) | evaluation failure |
| `builtin/semantics/unValueData` | [nested-wrong-quantity](protocol-version-11/v3/builtin/semantics/unValueData/nested-wrong-quantity/nested-wrong-quantity.uplc) | evaluation failure |
| `builtin/semantics/valueContains` | [fewer-assets](protocol-version-11/v3/builtin/semantics/valueContains/fewer-assets/fewer-assets.uplc) | Success |
| `builtin/semantics/valueData` | [assets-40000](protocol-version-11/v3/builtin/semantics/valueData/assets-40000/assets-40000.uplc) | Success |
| `builtin/semantics/valueData` | [assets-40001](protocol-version-11/v3/builtin/semantics/valueData/assets-40001/assets-40001.uplc) | evaluation failure |
| `builtin/semantics/writeBits` | [empty-bool-indices](protocol-version-11/v3/builtin/semantics/writeBits/empty-bool-indices/empty-bool-indices.uplc) | evaluation failure |
| `program/version` | [case-core-1-0](protocol-version-11/v3/program/version/case-core-1-0/case-core-1-0.uplc) | parse/decode error |
| `program/version` | [core-1-2](protocol-version-11/v3/program/version/core-1-2/core-1-2.uplc) | parse/decode error |
| `term/apply` | [apply-across-checkpoint](protocol-version-11/v3/term/apply/apply-across-checkpoint/apply-across-checkpoint.uplc) | Success |
| `term/apply` | [constructor-as-function](protocol-version-11/v3/term/apply/constructor-as-function/constructor-as-function.uplc) | evaluation failure |
| `term/apply` | [delay-as-function](protocol-version-11/v3/term/apply/delay-as-function/delay-as-function.uplc) | evaluation failure |
| `term/apply` | [force-across-checkpoint](protocol-version-11/v3/term/apply/force-across-checkpoint/force-across-checkpoint.uplc) | Success |
| `term/case` | [free-unselected-branch](protocol-version-11/v3/term/case/free-unselected-branch/free-unselected-branch.uplc) | evaluation failure |
| `term/case` | [unsupported-builtin](protocol-version-11/v3/term/case/unsupported-builtin/unsupported-builtin.uplc) | evaluation failure |
| `term/case` | [unsupported-delay](protocol-version-11/v3/term/case/unsupported-delay/unsupported-delay.uplc) | evaluation failure |
| `term/case` | [unsupported-g1](protocol-version-11/v3/term/case/unsupported-g1/unsupported-g1.uplc) | evaluation failure |
| `term/case` | [unsupported-g2](protocol-version-11/v3/term/case/unsupported-g2/unsupported-g2.uplc) | evaluation failure |
| `term/case` | [unsupported-ml-result](protocol-version-11/v3/term/case/unsupported-ml-result/unsupported-ml-result.uplc) | evaluation failure |
| `term/case` | [unsupported-string](protocol-version-11/v3/term/case/unsupported-string/unsupported-string.uplc) | evaluation failure |
| `term/case` | [unsupported-value](protocol-version-11/v3/term/case/unsupported-value/unsupported-value.uplc) | evaluation failure |
| `term/constant-case` | [array](protocol-version-11/v3/term/constant-case/array/array.uplc) | evaluation failure |
| `term/constant-case` | [bytestring](protocol-version-11/v3/term/constant-case/bytestring/bytestring.uplc) | evaluation failure |
| `term/constant-case/list` | [list-three-branches](protocol-version-11/v3/term/constant-case/list/list-three-branches/list-three-branches.uplc) | evaluation failure |
| `term/constant-case/list` | [list-zero-branches](protocol-version-11/v3/term/constant-case/list/list-zero-branches/list-zero-branches.uplc) | evaluation failure |
| `term/constr` | [fields-1024](protocol-version-11/v3/term/constr/fields-1024/fields-1024.uplc) | Success |
| `term/constr` | [fields-1025](protocol-version-11/v3/term/constr/fields-1025/fields-1025.uplc) | parse/decode error |
| `term/constr` | [fields-193](protocol-version-11/v3/term/constr/fields-193/fields-193.uplc) | Success |
| `term/constr` | [free-delayed-field](protocol-version-11/v3/term/constr/free-delayed-field/free-delayed-field.uplc) | evaluation failure |
| `term/constr` | [missing-field-list-bit](protocol-version-11/v3/term/constr/missing-field-list-bit/missing-field-list-bit.flat) | parse/decode error |
| `term/constr` | [tag-eleven-bytes](protocol-version-11/v3/term/constr/tag-eleven-bytes/tag-eleven-bytes.uplc) | parse/decode error |
| `term/constr` | [wrapped-tag](protocol-version-11/v3/term/constr/wrapped-tag/wrapped-tag.uplc) | evaluation failure |
| `term/delay` | [capture-in-delay](protocol-version-11/v3/term/delay/capture-in-delay/capture-in-delay.uplc) | Success |
| `term/delay` | [free-body](protocol-version-11/v3/term/delay/free-body/free-body.uplc) | evaluation failure |
| `term/force` | [force-constructor](protocol-version-11/v3/term/force/force-constructor/force-constructor.uplc) | evaluation failure |
| `term/lam` | [capture-in-case](protocol-version-11/v3/term/lam/capture-in-case/capture-in-case.uplc) | Success |
| `term/lam` | [free-body](protocol-version-11/v3/term/lam/free-body/free-body.uplc) | evaluation failure |
| `term/lam` | [zero-index](protocol-version-11/v3/term/lam/zero-index/zero-index.flat) | evaluation failure |
| `term/parser` | [builtin-keyword](protocol-version-11/v3/term/parser/builtin-keyword/builtin-keyword.uplc) | parse/decode error |
| `term/parser` | [comment-at-eof](protocol-version-11/v3/term/parser/comment-at-eof/comment-at-eof.uplc) | Success |
| `term/parser` | [comment-before-cr](protocol-version-11/v3/term/parser/comment-before-cr/comment-before-cr.uplc) | Success |
| `term/parser` | [constant-keyword](protocol-version-11/v3/term/parser/constant-keyword/constant-keyword.uplc) | parse/decode error |
| `term/parser` | [delay-keyword](protocol-version-11/v3/term/parser/delay-keyword/delay-keyword.uplc) | parse/decode error |
| `term/parser` | [empty-input](protocol-version-11/v3/term/parser/empty-input/empty-input.uplc) | parse/decode error |
| `term/parser` | [empty-suffix](protocol-version-11/v3/term/parser/empty-suffix/empty-suffix.uplc) | parse/decode error |
| `term/parser` | [error-keyword](protocol-version-11/v3/term/parser/error-keyword/error-keyword.uplc) | parse/decode error |
| `term/parser` | [excess-final-padding](protocol-version-11/v3/term/parser/excess-final-padding/excess-final-padding.flat) | parse/decode error |
| `term/parser` | [force-keyword](protocol-version-11/v3/term/parser/force-keyword/force-keyword.uplc) | parse/decode error |
| `term/parser` | [lambda-keyword](protocol-version-11/v3/term/parser/lambda-keyword/lambda-keyword.uplc) | parse/decode error |
| `term/parser` | [lambda-without-body](protocol-version-11/v3/term/parser/lambda-without-body/lambda-without-body.uplc) | parse/decode error |
| `term/parser` | [leading-digit](protocol-version-11/v3/term/parser/leading-digit/leading-digit.uplc) | parse/decode error |
| `term/parser` | [leading-underscore](protocol-version-11/v3/term/parser/leading-underscore/leading-underscore.uplc) | parse/decode error |
| `term/parser` | [misaligned-final-padding](protocol-version-11/v3/term/parser/misaligned-final-padding/misaligned-final-padding.flat) | parse/decode error |
| `term/parser` | [missing-body](protocol-version-11/v3/term/parser/missing-body/missing-body.uplc) | parse/decode error |
| `term/parser` | [missing-comment-end](protocol-version-11/v3/term/parser/missing-comment-end/missing-comment-end.uplc) | parse/decode error |
| `term/parser` | [missing-final-padding-bit](protocol-version-11/v3/term/parser/missing-final-padding-bit/missing-final-padding-bit.flat) | parse/decode error |
| `term/parser` | [missing-final-padding-byte](protocol-version-11/v3/term/parser/missing-final-padding-byte/missing-final-padding-byte.flat) | parse/decode error |
| `term/parser` | [name-after-z](protocol-version-11/v3/term/parser/name-after-z/name-after-z.uplc) | parse/decode error |
| `term/parser` | [non-numeric-suffix](protocol-version-11/v3/term/parser/non-numeric-suffix/non-numeric-suffix.uplc) | parse/decode error |
| `term/parser` | [quoted-name](protocol-version-11/v3/term/parser/quoted-name/quoted-name.uplc) | parse/decode error |
| `term/parser` | [reserved-term](protocol-version-11/v3/term/parser/reserved-term/reserved-term.uplc) | parse/decode error |
| `term/parser` | [signed-constructor-tag](protocol-version-11/v3/term/parser/signed-constructor-tag/signed-constructor-tag.uplc) | parse/decode error |
| `term/parser` | [signed-major-version](protocol-version-11/v3/term/parser/signed-major-version/signed-major-version.uplc) | parse/decode error |
| `term/parser` | [signed-minor-version](protocol-version-11/v3/term/parser/signed-minor-version/signed-minor-version.uplc) | parse/decode error |
| `term/parser` | [signed-patch-version](protocol-version-11/v3/term/parser/signed-patch-version/signed-patch-version.uplc) | parse/decode error |
| `term/parser` | [trailing-flat-byte](protocol-version-11/v3/term/parser/trailing-flat-byte/trailing-flat-byte.flat) | parse/decode error |
| `term/parser` | [trailing-uplc-term](protocol-version-11/v3/term/parser/trailing-uplc-term/trailing-uplc-term.uplc) | parse/decode error |
| `term/parser` | [truncated-name](protocol-version-11/v3/term/parser/truncated-name/truncated-name.uplc) | parse/decode error |
| `term/parser` | [truncated-name-suffix](protocol-version-11/v3/term/parser/truncated-name-suffix/truncated-name-suffix.uplc) | parse/decode error |
| `term/parser` | [truncated-tag](protocol-version-11/v3/term/parser/truncated-tag/truncated-tag.uplc) | parse/decode error |
| `term/parser` | [truncated-version](protocol-version-11/v3/term/parser/truncated-version/truncated-version.uplc) | parse/decode error |
| `term/parser` | [unclosed-program](protocol-version-11/v3/term/parser/unclosed-program/unclosed-program.uplc) | parse/decode error |
| `term/parser` | [unknown-builtin](protocol-version-11/v3/term/parser/unknown-builtin/unknown-builtin.uplc) | parse/decode error |
| `term/parser` | [unknown-term](protocol-version-11/v3/term/parser/unknown-term/unknown-term.uplc) | parse/decode error |
| `term/parser` | [unterminated-string](protocol-version-11/v3/term/parser/unterminated-string/unterminated-string.uplc) | parse/decode error |

### Protocol 12 · Plutus V1

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/consByteString` | [wrapped-byte](protocol-version-12/v1/builtin/semantics/consByteString/wrapped-byte/wrapped-byte.uplc) | Success |

### Protocol 12 · Plutus V2

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/consByteString` | [wrapped-byte](protocol-version-12/v2/builtin/semantics/consByteString/wrapped-byte/wrapped-byte.uplc) | Success |

### Protocol 12 · Plutus V3

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/consByteString` | [strict-byte](protocol-version-12/v3/builtin/semantics/consByteString/strict-byte/strict-byte.uplc) | evaluation failure |
| `term/case` | [data-before-core-1-2](protocol-version-12/v3/term/case/data-before-core-1-2/data-before-core-1-2.uplc) | evaluation failure |
| `term/case` | [data-bytes](protocol-version-12/v3/term/case/data-bytes/data-bytes.uplc) | evaluation failure |
| `term/case` | [data-empty-fields](protocol-version-12/v3/term/case/data-empty-fields/data-empty-fields.uplc) | Success |
| `term/case` | [data-index-equal-to-count](protocol-version-12/v3/term/case/data-index-equal-to-count/data-index-equal-to-count.uplc) | evaluation failure |
| `term/case` | [data-integer](protocol-version-12/v3/term/case/data-integer/data-integer.uplc) | evaluation failure |
| `term/case` | [data-list](protocol-version-12/v3/term/case/data-list/data-list.uplc) | evaluation failure |
| `term/case` | [data-map](protocol-version-12/v3/term/case/data-map/data-map.uplc) | evaluation failure |
| `term/case` | [data-max-tag](protocol-version-12/v3/term/case/data-max-tag/data-max-tag.uplc) | evaluation failure |
| `term/case` | [data-no-branches](protocol-version-12/v3/term/case/data-no-branches/data-no-branches.uplc) | evaluation failure |
| `term/case` | [data-non-function](protocol-version-12/v3/term/case/data-non-function/data-non-function.uplc) | evaluation failure |
| `term/case` | [data-select-second](protocol-version-12/v3/term/case/data-select-second/data-select-second.uplc) | Success |
| `term/case` | [free-unselected-branch](protocol-version-12/v3/term/case/free-unselected-branch/free-unselected-branch.uplc) | evaluation failure |
| `term/constr` | [free-delayed-field](protocol-version-12/v3/term/constr/free-delayed-field/free-delayed-field.uplc) | evaluation failure |

### Protocol 12 · Plutus V4

| Group | Case | Expected outcome |
| --- | --- | --- |
| `builtin/semantics/addInteger` | [core-1-2](protocol-version-12/v4/builtin/semantics/addInteger/core-1-2/core-1-2.uplc) | Success |
| `builtin/semantics/consByteString` | [strict-byte](protocol-version-12/v4/builtin/semantics/consByteString/strict-byte/strict-byte.uplc) | evaluation failure |

[names]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/untyped-grammar.tex#L18-L23
[identifier]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/plutus-core/src/PlutusCore/Name/Unique.hs#L74-L87
[quoted]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/plutus-core/src/PlutusCore/Parser/ParserCommon.hs#L215-L236
[index]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/flat-serialisation.tex#L841-L848
[word]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/plutus-core/src/PlutusCore/FlatInstances.hs#L362-L366
[closed]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/untyped-grammar.tex#L103-L111
[phase]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/flat-serialisation.tex#L862-L867
[scope]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/untyped-plutus-core/src/UntypedPlutusCore/Check/Scope.hs#L44-L69
[version]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-ledger-api/src/PlutusLedgerApi/Common/ProtocolVersions.hs#L85-L91
[mode]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-ledger-api/src/PlutusLedgerApi/Common/Eval.hs#L130-L134
[pad]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/flat-serialisation.tex#L80-L109
[end]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/flat-serialisation.tex#L359-L370
[filler]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/flat/src/PlutusCore/Flat/Decoder/Strict.hs#L301-L318
[post]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/flat/src/PlutusCore/Flat/Filler.hs#L26-L37
[finish]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/flat/src/PlutusCore/Flat/Filler.hs#L76-L81
[bls]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/flat-serialisation.tex#L608-L618
[tags]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/plutus-core/src/PlutusCore/Default/Universe.hs#L1137-L1158
[list]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/plutus-core/src/PlutusCore/Default/Universe.hs#L167-L187
[empty]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/flat/src/PlutusCore/Flat/Decoder/Strict.hs#L60-L88
[g1]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/plutus-core/src/PlutusCore/Crypto/BLS12_381/G1.hs#L86-L94
[payload]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/flat-serialisation.tex#L582-L584
[data]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/data-cbor.tex#L445-L468
[integer]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/data-cbor.tex#L315-L326
[encoding]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/doc/plutus-core-spec/data-cbor.tex#L345-L368
[hsdata]: https://github.com/IntersectMBO/plutus/blob/7272e4c7e375d557a9622950ef497148a4ee67f6/plutus-core/plutus-core/src/PlutusCore/Data.hs#L277-L307
