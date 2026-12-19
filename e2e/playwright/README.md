# Playwright Web E2E Slot (Option D — Future Web Expansion)

When expanding **Fitness Tracker** to Web (`flutter create --platforms=web .`), configure Playwright with:

```ts
use: {
  testIdAttribute: 'flt-semantics-identifier',
}
```

Launch the Web build with `--dart-define=ENABLE_SEMANTICS=true` and reuse the exact identifiers from `lib/core/constants/test_keys.dart` (e.g., `btn_start_empty_workout`, `nav_history`, `nav_exercises`, `nav_body`).
