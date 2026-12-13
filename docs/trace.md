# Planted Contract Crash — Annotated Stack Trace (`R38`)

Triggered intentionally during verification by feeding `"population": "125836021"` (a `String` instead of a JSON number) to `Country.fromJson` inside `CatalogueModel.load()` without repository exception mapping.

## Captured Verbatim Trace

```text
type 'String' is not a subtype of type 'num' in type cast
#0      new Country.fromJson (package:travel_planner/features/catalogue/country.dart:153:39)
#1      _UnmappedBrokenCountryRepo.getAll (file:///Users/Rassul/.gemini/antigravity/brain/5e1028aa-3505-4255-a8a9-d7e380dc846c/scratch/capture_tp_trace_test.dart:20:29)
#2      CatalogueModel.load (package:travel_planner/features/catalogue/catalogue_model.dart:40:55)
#3      main.<anonymous closure> (file:///Users/Rassul/.gemini/antigravity/brain/5e1028aa-3505-4255-a8a9-d7e380dc846c/scratch/capture_tp_trace_test.dart:43:19)
#4      Declarer.test.<anonymous closure>.<anonymous closure> (package:test_api/src/backend/declarer.dart:253:25)
<asynchronous suspension>
#5      Declarer.test.<anonymous closure> (package:test_api/src/backend/declarer.dart:250:11)
<asynchronous suspension>
#6      Invoker._waitForOutstandingCallbacks.<anonymous closure> (package:test_api/src/backend/invoker.dart:318:9)
<asynchronous suspension>
```

## Annotation

1. **Message:** `type 'String' is not a subtype of type 'num' in type cast`
2. **First own frame (`#0`) & column:** `new Country.fromJson (package:travel_planner/features/catalogue/country.dart:153:39)` — line `153`, column `39`, directly at `(json['population'] as num).toInt()`.
3. **Call path:** `Country.fromJson` (`country.dart:153:39`) <- `getAll()` <- `CatalogueModel.load` (`catalogue_model.dart:40:55`) <- test runner (`<asynchronous suspension>`).
4. **Why `#0` is right to throw and wrong to fix:** `Country.fromJson` should reject contract violations loudly at the exact broken field (`R15`) instead of masking invalid JSON; `HttpCountryRepository._parseList` catches `TypeError` and wraps it into `BadResponseException('countries field type mismatch: ...')`, which `ApiErrorView` renders cleanly with `Retry`.
