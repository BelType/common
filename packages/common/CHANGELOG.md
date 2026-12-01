# Changelog

## 0.1.3 — 2026-12-01

- **`@beltype/common/data-beltype` names the generated marker**: `GENERATED_ATTRIBUTE`, `data-beltype-generated`, the attribute a printer's preparation sets on every element it makes from generated content, and its values, the type `GeneratedPseudo` (`before`, `after`, `marker`) and the frozen list `GENERATED_PSEUDOS`. Caster sets it and Cicero's `content()` skips what carries it, so a running head set from a heading whose `::before` Caster made real reads the heading without its number (ruling of 2026-11-07). SPEC Article 3 gains clause 5. Until both pin a release that has it, each spells the literal in one constant citing this export.
- **SPEC Article 1 amended**: the floor holds four modules (`errors`, `data-beltype`, `flags`, `mime`; it said three, stale since `flags`), and the repository holds other packages beside it, each with its own `SPEC.md`. The repository is now a pnpm workspace and this package lives in `packages/common`; a release is a tag `common-vX.Y.Z`. No code change.
- **SPEC Article 2 amended, Article 6 added**: Article 2 named three error subclasses and no state beyond `code`, stale since 0.1.2; it now names `FlagError` as the fourth and its two fields, `owner` and `flag`. Article 6 is the `flags` module, which had no article: the table, `resolve`, `parse` and their refusals, as the code does them. No code change.
- **The release workflow can publish this package.** The root `package.json` named `packageManager: pnpm@10.29.3` while the workflow asks `pnpm/action-setup` for version 10, and the action refuses two versions, so a `common-v` tag stopped at the pnpm step before publishing. The line is gone; the workflow's version stands.
- **The source headers cite where things live now.** The decision record is in `codeberg.org/BelType/decisions`, the engine's registry and the test that pins it to this grammar are in `codeberg.org/BelType/cicero` (`src/data-beltype.ts`, `test/common-agreement.test.ts`), and the dated CHANGELOG entries, the plan and `packages/core/src` are named as the BelType monorepo's, at `github.com/egildo/beltype`. Comments only: the build with comments removed is byte for byte the same.

## 0.1.2 — 2026-11-03

- **`@beltype/common/flags`**: the shape every package declares its flags in, lifted from Caster's `options.ts`. `defineFlags(owner, table)` answers the defaults, a `resolve` that fills them and refuses an unknown name or a value outside the row, and a `parse` that turns a command-line string into a value. `FlagError`, in `errors`, carries the `owner` and the `flag`. Nothing existing changes.
- **A number flag's refusal quotes what was typed.** `parse('rasterDpi', 'abc')` said `got null`, because `Number('abc')` is NaN and JSON spells it `null`; it now says `got "abc"`.

## 0.1.1 — 2026-10-30

- **The first release through the workflow**, `.github/workflows/release.yml`: a tag `vX.Y.Z` publishes to npm by trusted publishing, with provenance and no token, once the tag, `package.json` and this heading agree. `repository.url` names the GitHub mirror, as npm's provenance asks; `homepage` and `bugs` name Codeberg. No code change.

## 0.1.0 — 2026-10-29

- **Common leaves the BelType monorepo.** `errors`, `data-beltype` and `mime` move from `packages/common/src/` of `github.com/egildo/beltype`, at `main` f48afcef, into this repository, as TypeScript. The port is mechanical: a codemod turned the JSDoc types into annotations, and each emitted `.js` reads the same as the `.js` it came from once both are minified with comments dropped. The code is unchanged. `paths`, `logger`, `html` and the engine seam's types stay behind; the CLI is not being ported.
