# Cardano Plutus dataset

This dataset extends the [original UPLC conformance archive](https://pub-2239d82d9a074482b2eb2c886191cb4e.r2.dev/uplc-conformance.tar.zst)
with 109 manual cases. It includes all 1,064 original UPLC programs and the six cost models.

The archive pairs [constr-07](protocol-version-11/v3/term/constr/constr-07/constr-07.uplc)
with a different Flat program. The UPLC tag `-5` is invalid and has no unsigned Flat encoding.
[wrapped-tag](protocol-version-11/v3/term/constr/wrapped-tag/wrapped-tag.flat) keeps the original
Flat bytes with matching UPLC. Its valid tag `18446744073709551611` allows evaluation to reach `(error)`.

## CI expectations

[expectations.json](expectations.json) lists the cases CI runs. It combines the
[PRAGMA expectations](https://github.com/pragma-org/node-diversity-conformance/blob/main/scenarios/uplc-conformance/expectations.json)
for the original programs with the outcomes and budgets of the manual cases.
Add an entry for each new case and Plutus version, including the protocol version.

For seven V3 `dropList` cases under protocol 11, CI uses PRAGMA's `out of budget` result
and a null budget. The archive's companion files retain their original values.

## Manually added cases

Each link opens the input program. The same directory contains its `.uplc.expected` and `.budget` files.
The manual outcomes and budgets are derived expectations awaiting verification with a reference evaluator.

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
| `builtin/semantics/expModInteger` | [delayed-builtin](protocol-version-10/v3/builtin/semantics/expModInteger/delayed-builtin/delayed-builtin.uplc) | parse/decode error |
| `builtin/semantics/indexByteString` | [one-byte-over-limit](protocol-version-10/v3/builtin/semantics/indexByteString/one-byte-over-limit/one-byte-over-limit.uplc) | Success |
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
| `builtin/parser/constant-type` | [data](protocol-version-11/v3/builtin/parser/constant-type/data/data.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [header-31](protocol-version-11/v3/builtin/parser/constant-type/header-31/header-31.uplc) | Success |
| `builtin/parser/constant-type` | [header-33](protocol-version-11/v3/builtin/parser/constant-type/header-33/header-33.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [integer](protocol-version-11/v3/builtin/parser/constant-type/integer/integer.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [string](protocol-version-11/v3/builtin/parser/constant-type/string/string.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [unit](protocol-version-11/v3/builtin/parser/constant-type/unit/unit.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [unsupported-application](protocol-version-11/v3/builtin/parser/constant-type/unsupported-application/unsupported-application.uplc) | parse/decode error |
| `builtin/parser/constant-type` | [value](protocol-version-11/v3/builtin/parser/constant-type/value/value.uplc) | parse/decode error |
| `builtin/parser/data` | [bytes](protocol-version-11/v3/builtin/parser/data/bytes/bytes.uplc) | parse/decode error |
| `builtin/parser/data` | [constructor](protocol-version-11/v3/builtin/parser/data/constructor/constructor.uplc) | parse/decode error |
| `builtin/parser/data` | [integer](protocol-version-11/v3/builtin/parser/data/integer/integer.uplc) | parse/decode error |
| `builtin/parser/data` | [list](protocol-version-11/v3/builtin/parser/data/list/list.uplc) | parse/decode error |
| `builtin/parser/data` | [map](protocol-version-11/v3/builtin/parser/data/map/map.uplc) | parse/decode error |
| `builtin/parser/data` | [unknown](protocol-version-11/v3/builtin/parser/data/unknown/unknown.uplc) | parse/decode error |
| `builtin/parser/value` | [value-type](protocol-version-11/v3/builtin/parser/value/value-type/value-type.uplc) | Success |
| `builtin/semantics/chooseUnit` | [integer-instead-of-unit](protocol-version-11/v3/builtin/semantics/chooseUnit/integer-instead-of-unit/integer-instead-of-unit.uplc) | evaluation failure |
| `builtin/semantics/consByteString` | [strict-byte](protocol-version-11/v3/builtin/semantics/consByteString/strict-byte/strict-byte.uplc) | evaluation failure |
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
| `builtin/semantics/headList` | [prepended](protocol-version-11/v3/builtin/semantics/headList/prepended/prepended.uplc) | Success |
| `builtin/semantics/indexByteString` | [last-byte-at-limit](protocol-version-11/v3/builtin/semantics/indexByteString/last-byte-at-limit/last-byte-at-limit.uplc) | Success |
| `builtin/semantics/indexByteString` | [one-byte-over-limit](protocol-version-11/v3/builtin/semantics/indexByteString/one-byte-over-limit/one-byte-over-limit.uplc) | evaluation failure |
| `builtin/semantics/integerToByteString/big-endian/bounded` | [width-exhausts-memory](protocol-version-11/v3/builtin/semantics/integerToByteString/big-endian/bounded/width-exhausts-memory/width-exhausts-memory.uplc) | out of budget |
| `builtin/semantics/integerToByteString/big-endian/bounded` | [width-saturates-cost](protocol-version-11/v3/builtin/semantics/integerToByteString/big-endian/bounded/width-saturates-cost/width-saturates-cost.uplc) | out of budget |
| `builtin/semantics/integerToByteString/big-endian/bounded` | [width-under-memory-budget](protocol-version-11/v3/builtin/semantics/integerToByteString/big-endian/bounded/width-under-memory-budget/width-under-memory-budget.uplc) | evaluation failure |
| `builtin/semantics/listToArray` | [prepend-to-slice](protocol-version-11/v3/builtin/semantics/listToArray/prepend-to-slice/prepend-to-slice.uplc) | Success |
| `builtin/semantics/lookupCoin` | [absent-currency](protocol-version-11/v3/builtin/semantics/lookupCoin/absent-currency/absent-currency.uplc) | Success |
| `builtin/semantics/mkCons` | [list-of-arrays](protocol-version-11/v3/builtin/semantics/mkCons/list-of-arrays/list-of-arrays.uplc) | Success |
| `builtin/semantics/mkCons` | [list-of-lists](protocol-version-11/v3/builtin/semantics/mkCons/list-of-lists/list-of-lists.uplc) | Success |
| `builtin/semantics/mkCons` | [list-of-values](protocol-version-11/v3/builtin/semantics/mkCons/list-of-values/list-of-values.uplc) | Success |
| `builtin/semantics/mkCons` | [nested-type-mismatch](protocol-version-11/v3/builtin/semantics/mkCons/nested-type-mismatch/nested-type-mismatch.uplc) | evaluation failure |
| `builtin/semantics/mkCons` | [prepend-to-slice](protocol-version-11/v3/builtin/semantics/mkCons/prepend-to-slice/prepend-to-slice.uplc) | Success |
| `builtin/semantics/mkCons` | [string-and-bytes](protocol-version-11/v3/builtin/semantics/mkCons/string-and-bytes/string-and-bytes.uplc) | Success |
| `builtin/semantics/mkCons` | [unit-and-bool](protocol-version-11/v3/builtin/semantics/mkCons/unit-and-bool/unit-and-bool.uplc) | Success |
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
| `builtin/semantics/tailList` | [drop-prepended-head](protocol-version-11/v3/builtin/semantics/tailList/drop-prepended-head/drop-prepended-head.uplc) | Success |
| `builtin/semantics/tailList` | [head-after-tail](protocol-version-11/v3/builtin/semantics/tailList/head-after-tail/head-after-tail.uplc) | Success |
| `builtin/semantics/tailList` | [singleton](protocol-version-11/v3/builtin/semantics/tailList/singleton/singleton.uplc) | Success |
| `builtin/semantics/tailList` | [slice-of-slice](protocol-version-11/v3/builtin/semantics/tailList/slice-of-slice/slice-of-slice.uplc) | Success |
| `builtin/semantics/unValueData` | [nested-wrong-quantity](protocol-version-11/v3/builtin/semantics/unValueData/nested-wrong-quantity/nested-wrong-quantity.uplc) | evaluation failure |
| `builtin/semantics/valueContains` | [fewer-assets](protocol-version-11/v3/builtin/semantics/valueContains/fewer-assets/fewer-assets.uplc) | Success |
| `builtin/semantics/valueData` | [assets-40000](protocol-version-11/v3/builtin/semantics/valueData/assets-40000/assets-40000.uplc) | Success |
| `builtin/semantics/valueData` | [assets-40001](protocol-version-11/v3/builtin/semantics/valueData/assets-40001/assets-40001.uplc) | evaluation failure |
| `program/version` | [case-core-1-0](protocol-version-11/v3/program/version/case-core-1-0/case-core-1-0.uplc) | parse/decode error |
| `program/version` | [core-1-2](protocol-version-11/v3/program/version/core-1-2/core-1-2.uplc) | parse/decode error |
| `term/constant-case` | [array](protocol-version-11/v3/term/constant-case/array/array.uplc) | evaluation failure |
| `term/constant-case` | [bytestring](protocol-version-11/v3/term/constant-case/bytestring/bytestring.uplc) | evaluation failure |
| `term/constant-case/list` | [list-three-branches](protocol-version-11/v3/term/constant-case/list/list-three-branches/list-three-branches.uplc) | evaluation failure |
| `term/constant-case/list` | [list-zero-branches](protocol-version-11/v3/term/constant-case/list/list-zero-branches/list-zero-branches.uplc) | evaluation failure |
| `term/constr` | [fields-1024](protocol-version-11/v3/term/constr/fields-1024/fields-1024.uplc) | Success |
| `term/constr` | [fields-1025](protocol-version-11/v3/term/constr/fields-1025/fields-1025.uplc) | parse/decode error |
| `term/constr` | [fields-193](protocol-version-11/v3/term/constr/fields-193/fields-193.uplc) | Success |
| `term/constr` | [wrapped-tag](protocol-version-11/v3/term/constr/wrapped-tag/wrapped-tag.uplc) | evaluation failure |
| `term/delay` | [capture-in-delay](protocol-version-11/v3/term/delay/capture-in-delay/capture-in-delay.uplc) | Success |
| `term/lam` | [capture-in-case](protocol-version-11/v3/term/lam/capture-in-case/capture-in-case.uplc) | Success |
| `term/parser` | [builtin-keyword](protocol-version-11/v3/term/parser/builtin-keyword/builtin-keyword.uplc) | parse/decode error |
| `term/parser` | [constant-keyword](protocol-version-11/v3/term/parser/constant-keyword/constant-keyword.uplc) | parse/decode error |
| `term/parser` | [delay-keyword](protocol-version-11/v3/term/parser/delay-keyword/delay-keyword.uplc) | parse/decode error |
| `term/parser` | [error-keyword](protocol-version-11/v3/term/parser/error-keyword/error-keyword.uplc) | parse/decode error |
| `term/parser` | [force-keyword](protocol-version-11/v3/term/parser/force-keyword/force-keyword.uplc) | parse/decode error |
| `term/parser` | [lambda-keyword](protocol-version-11/v3/term/parser/lambda-keyword/lambda-keyword.uplc) | parse/decode error |
| `term/parser` | [lambda-without-body](protocol-version-11/v3/term/parser/lambda-without-body/lambda-without-body.uplc) | parse/decode error |
| `term/parser` | [missing-comment-end](protocol-version-11/v3/term/parser/missing-comment-end/missing-comment-end.uplc) | parse/decode error |
| `term/parser` | [unclosed-program](protocol-version-11/v3/term/parser/unclosed-program/unclosed-program.uplc) | parse/decode error |
| `term/parser` | [unknown-term](protocol-version-11/v3/term/parser/unknown-term/unknown-term.uplc) | parse/decode error |
| `term/parser` | [unterminated-string](protocol-version-11/v3/term/parser/unterminated-string/unterminated-string.uplc) | parse/decode error |
