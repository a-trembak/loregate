# Config main call-site checklist

Canonical gate when the diff adds or keeps application / environment
configuration keys (YAML, properties, `@ConfigurationProperties` fields,
feature flags) that must drive **runtime product** behavior.

Companion always-on rule: `rules/tests-independent-of-production.mdc`.
Do **not** hardcode product names or ticket ids.

---

## CS1 — Every shipped config key must have a main-code call site

**Trigger:** the diff adds or edits keys under production config
(`application.yml` / `application-*.yml` excluding test-only profiles,
`.properties`, `@ConfigurationProperties` / `@Value` binding types) **or** a
human / reviewer claims a key is “only in tests” / “unused”.

**Required check:**

1. List every new or changed production config key in the review range.
2. For each key, find a **main** (non-test) call site that reads the bound
   value on a product path (getter use, `@Value` injection into a live bean,
   framework property that the runtime actually consults).
3. Binder / properties unit tests, fixture loaders, and “prove the key binds”
   checks **do not** count as call sites.
4. If no main call site exists: `must-fix` — wire the key into product code,
   or remove the key and any test that existed only for it.
5. Coverage note when this gate runs:
   `config_main_call_sites: pass|fail|skipped|n/a` (optional short table of
   key → call site on `pass`).

**Anti-pattern:** keeping YAML / property defaults “documented” while only
tests assert binding; answering “the properties test covers it” without a
main-code reader.

**Illustration only:** a `cache-ttl` key in `application.yml` with a field
default and a binder test, while the cache stamp hardcodes sixty seconds and
never calls `getCacheTtl()`.
