---
bc-version: [all]
domain: data-modeling
keywords: [primary-key, record-get, code, text, type-mismatch, field-length, lookup, case-sensitivity]
technologies: [al]
countries: [w1]
application-area: [all]
---

# Record.Get variables must match the table's primary key field types and lengths

## Description

In AL, `Record.Get(...)` accepts `Code` and `Text` arguments interchangeably without a compile-time error or standard analyzer diagnostic when a `Code[N]` variable is passed for a `Text[M]` primary key field, or when the variable's declared length is shorter than the target key field (empirical observation).

Because `Code` automatically converts every assigned value to uppercase and trims leading and trailing spaces, assigning mixed-case or external text into a `Code` variable alters the value before `Record.Get(...)` executes. When the target primary key field is `Text` (for example a composite key of `(Code[20], Text[50])`), stored records preserve original casing and up to the full `Text` length. Looking up that record with a `Code` variable — especially when populated via `CopyStr(..., 1, MaxStrLen(Var))` and guarded by `if Rec.Get(...) then` — silently fails to match existing records on case-sensitive comparisons or longer values, producing no compiler warning and no runtime error.

## Best Practice

Before declaring variables or parameters passed to `Record.Get(...)` (or key-matching `SetRange` calls), inspect the target table's primary key definition and match each key field's exact data type (`Code` vs `Text`) and maximum length.

- Declare the lookup variable as `Text[N]` with the target field's length whenever the corresponding primary key field is `Text[N]`, so original casing, whitespace, and length are preserved.
- Declare the lookup variable with at least the target key field's length (matching it exactly for single-value lookups) so `CopyStr` with `MaxStrLen` or direct assignment cannot silently truncate valid keys.
- Do not flag passing a `Text` variable of sufficient length to a `Code` primary key field as a case-conversion defect, because `Code` keys are stored uppercase and do not lose case when queried from `Text`.

See sample: [`record-get-variables-must-match-primary-key-types.good.al`](record-get-variables-must-match-primary-key-types.good.al).

## Anti Pattern

Declaring a local variable or parameter as `Code[...]` and passing it to `Record.Get(...)` at a primary key position whose table field is `Text[...]`, or declaring a `Code`/`Text` lookup variable shorter than the target primary key field.

Signals to detect in review:

- A `Record.Get(...)` call where an argument variable is declared as `Code[...]` while the corresponding primary key field on the target table is `Text[...]`.
- A `Record.Get(...)` argument variable whose declared length is smaller than the corresponding primary key field's length, especially when populated with `CopyStr(..., 1, MaxStrLen(Var))` from external input (XML, JSON, APIs, or file imports).

See sample: [`record-get-variables-must-match-primary-key-types.bad.al`](record-get-variables-must-match-primary-key-types.bad.al).

## References

- [Code Data Type (Microsoft Learn)](https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/code/code-data-type): `Code` values are automatically converted to uppercase and have leading and trailing spaces removed.
- [Text Data Type (Microsoft Learn)](https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type): `Text` preserves character casing and spaces.
- [Record.Get Method (Microsoft Learn)](https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-get-method): retrieves a record by primary key values in key-field order.
- Absence of compiler and analyzer diagnostics for `Code`-to-`Text` and shorter-length `Record.Get` arguments is based on empirical observation in AL development.
