# DatHex Test Plan

DatHex is a single interactive Windows **batch (.bat) CLI script** that wraps
`winget`. It has no web frontend, no backend API, no build artifacts, and no
UI components — so several categories below don't apply in their usual form.
Each section says explicitly whether it applies, and if not, why, plus what
the closest real equivalent is.

Automated coverage lives in:
- `tests/DatHex.Tests.ps1` — static/security/unit/code-quality/dependency
  tests (Pester 5). Safe to run anywhere, no side effects, no elevation
  required. **28 tests.**
- `tests/DatHex.E2E.Tests.ps1` — opt-in live smoke test (Pester 5, tagged
  `E2E`). Launches the real `DatHex.bat` and exercises the language-select
  → Exit path, including invalid-language retry. Asserts clean process exit.
  Requires an elevated shell, `winget`, and internet; auto-skips otherwise.
- `.github/workflows/tests.yml` — runs the static suite on every push/PR.

---

## 1. Functional QA

**Applies.** Manual + scripted contract checks for the 5 menu options,
language switching, and the exclude flow.

- Automated (`DatHex.Tests.ps1`, `Describe 'Functional QA'`): all 5 menu
  options are defined; invalid language selections retry; EN/TR localization
  key sets match 1:1; the `PROMPT_EXCLUDE`/`MSG_EXCLUDE_INVALID`
  delayed-expansion regression is covered; temp-dir cleanup on every exit
  path out of the exclude flow. Temporary directories use unique names,
  bounded creation retries, and a localized failure message.
- Manual checklist (run `DatHex.bat` as Administrator):
  1. Language prompt shows both `1) English` and `2) Türkçe`; both routes work.
     Invalid choices should show an error and re-prompt before accepting `1` or `2`.
  2. `[1] Upgrade ALL` lists `winget upgrade` output, asks Y/N (or E/H),
     `N`/`H` returns to menu without upgrading.
  3. `[2] List upgradable apps` shows the same list winget itself reports,
     then returns to menu on any key.
  4. `[3] Change CLI color` — every preset 1-30 applies without error;
     `M` returns to menu without changing color; invalid input
     (e.g. `99`, `ZZ`) is rejected with a clear message and re-prompts.
  5. `[4] Exclude applications` — excluding a subset upgrades the rest
     only; excluding `M`/all-numbers/out-of-range input is handled per the
     validation messages; the unique `DatHex_*` temp folder is gone after
     every path out of this menu, and no shared/pre-existing temp path is
     removed.
  6. `[5] Exit` closes cleanly with the goodbye message.

## 2. Unit Testing

**Applies, adapted.** A batch script has no functions/modules to unit-test
in isolation, so "units" here are the script's independent regex/logic
rules, extracted and tested directly.

- `DatHex.Tests.ps1 → Describe 'Unit Testing'`: the numeric-preset regex
  (`^[0-9][0-9]*$`), the 2-digit/1-digit hex color regexes, and — most
  importantly — a check that **all 30 color presets map to unique 2-digit
  hex codes** (this is a direct regression test for the duplicate-preset
  bug fixed in `cfff12f`; verified by temporarily reverting to the pre-fix
  script and confirming the test fails there).

## 3. Component Testing

**Does not apply.** No UI components (React/Vue/etc.) exist. The nearest
analogue — treating each labelled block (`:change_color`, `:exclude_apps`,
`:upgrade_all`, …) as an isolated "component" — is covered instead under
Integration Testing (§4) and Functional QA (§1), since batch labels can't
be invoked or mocked in isolation the way a component can.

## 4. Integration Testing

**Applies, narrowly.** The points of integration are: batch script ↔
`winget` CLI, and batch script ↔ Windows console (`color`, `chcp`, ANSI/OEM
codepage).

- Automated (`DatHex.Tests.ps1 → Describe 'Security Testing'`): every
  `winget upgrade` invocation is checked to pass
  `--accept-package-agreements --accept-source-agreements` together
  (never one without the other), and the winget-missing fallback opens
  only the official `ms-appinstaller:` URI.
- Manual: run against a machine with a real pending upgrade and confirm
  `winget upgrade --id "<id>" ...` is invoked with the exact ID captured
  from the numbered list (off-by-one in `id_<n>.txt` mapping is the main
  risk here since the list is regenerated from parsed `winget upgrade`
  columns).

## 5. E2E Testing

**Applies.** `tests/DatHex.E2E.Tests.ps1` (Pester, tag `E2E`, opt-in) spawns
the real `DatHex.bat` as a child process, feeds it stdin (`1`/`2` then
`5`, plus an invalid language selection followed by `1`/`5`), and asserts
on stdout and exit code for both language paths and the retry path. It
deliberately never drives option `1` or `4` (real upgrade paths) — those
stay manual, run on a disposable VM/sandbox, never a machine with software
you care about, since a failed/interrupted `winget upgrade --all` is not
easily undone.

Run locally (from an elevated PowerShell, with `winget` + internet):
```powershell
Invoke-Pester -Path .\tests\DatHex.E2E.Tests.ps1 -Output Detailed
```
Not run in CI (see §16) since hosted runners aren't guaranteed to be
elevated or have `winget`, and driving the real interactive loop with no
real stdin risks hanging on the menu re-prompt.

## 6. Security Testing

**Applies, and is the highest-value category for this project** — the most
recent commit (`cfff12f`) was itself a security fix for a command-injection
hole in the "exclude applications" flow.

`DatHex.Tests.ps1 → Describe 'Security Testing'` covers:
- The `exclude_nums` user input is validated against an allow-list regex
  (`^[0-9, ]*$`) before it is parsed by the `for /f` loops. The test checks
  the sanitizer precedes the first tokenized delayed-expansion loop and that
  no old unquoted `for %%x in (%exclude_nums%)` loop remains. This guards
  against command injection from inputs such as `1 & calc.exe` or
  `1^&whoami`.
- The allow-list regex itself is exercised against known-bad payloads
  (`&`, `|`, `` ` ``, `$(...)`) to confirm they're rejected and legitimate
  input (`"2 5 7"`, `"1,2,3"`) is accepted.
- Admin-privilege check (`NET SESSION`) exists before any upgrade action.
- Internet-connectivity check exists before any winget call.
- No download/`start` calls to arbitrary hosts — only the official
  `ms-appinstaller:` URI when winget is missing.
- Every silent upgrade call passes both consent flags explicitly (no
  implicit "silently agree to whatever" gap).

Manual/exploratory (not automated — requires actually running the script):
attempt injection via the exclude prompt directly (`1 & echo pwned`,
`1|dir`, `1^&whoami`) and confirm the script rejects the input rather than
executing anything.

## 7. SEO Testing

**Does not apply.** DatHex has no website/web pages of its own; it's a CLI
tool distributed via a GitHub repo. The closest equivalent —
discoverability of the **README on GitHub** — is a documentation concern,
not SEO: `DatHex.Tests.ps1 → Describe 'Dependency Security'` confirms the
README references the LICENSE correctly, but keyword/meta-tag optimization
isn't a meaningful axis here.

## 8. Performance Testing

**Applies, narrowly.** There's no algorithmic hot path to benchmark — the
script's own performance surface is just "does it stay responsive and not
hang the user."

- `DatHex.Tests.ps1 → Describe 'Performance Testing'`: every transient
  `timeout /t N` used for info messages is ≤5 seconds (so the CLI doesn't
  needlessly block); the connectivity check uses a bounded `ping -n 2`
  (won't hang indefinitely on a dead connection).
- Out of scope: actual `winget upgrade` duration, which is entirely
  winget's/the network's performance, not DatHex's.

## 9. Accessibility Testing

**Applies, adapted for CLI.** No screen-reader/ARIA concerns (there's no
GUI), but the console-output equivalent is: don't make status meaning
depend on color alone, since users can and do change `CLI_COLOR` or run in
terminals with remapped palettes.

- `DatHex.Tests.ps1 → Describe 'Accessibility Testing'`: every status
  message class uses a text/symbol prefix (`[ERROR]`, `[X]`, `[!]`, `[i]`,
  `[~]`, `[✓]`) in addition to whatever CLI color is active, so meaning
  survives color changes or non-color terminals.
- Manual: verify output stays legible via `chcp 65001` in terminals that
  don't render the `✓` glyph (falls back to `?` or a box in some legacy
  consoles) — cosmetic only, doesn't block understanding since the `[i]`/
  `[X]` prefixes carry the meaning too.

## 10. Cross-Browser Testing

**Does not apply.** No browser involved anywhere in this project.

## 11. Responsive Testing

**Does not apply in the web sense.** The nearest real concern — does the
menu/box-drawing layout stay legible across different `cmd.exe`/Windows
Terminal window widths — is a minor cosmetic risk (the `*` banner and the
two-column color-preset list assume a reasonably wide window) but isn't
worth automating; call out visually during manual QA (§1) if a window
narrower than ~80 columns wraps the preset list awkwardly.

## 12. Visual Regression Testing

**Does not apply in the pixel-diff sense** (no rendered UI to screenshot).
The closest analogue — did the console *text* output change unexpectedly
between versions — is effectively covered by the EN/TR key-parity test in
§1/§2, which would catch an accidentally deleted or renamed message string.

## 13. API Testing

**Does not apply — no HTTP/RPC API.** The one external "API" DatHex talks
to is the `winget` CLI itself. Its usage is validated under Integration
Testing (§4) and Security Testing (§6): correct flags on every call, and
correct ID passed to `winget upgrade --id`.

## 14. Dependency Security

**Applies.** DatHex has exactly one runtime dependency: `winget` (the
OS-provided Windows Package Manager) — no npm/pip/NuGet/Chocolatey
packages are pulled in.

- `DatHex.Tests.ps1 → Describe 'Dependency Security'`: asserts the script
  contains no embedded package-manager install calls (`pip install`,
  `npm install`, `choco install`, `nuget install`), and that the LICENSE
  file exists and is correctly referenced from the README.
- Manual: periodically confirm `https://aka.ms/getwinget` /
  `ms-appinstaller:` still resolves to the official Microsoft App
  Installer listing (only relevant if Microsoft ever changes that URI
  scheme).

## 15. Code Quality Testing

**Applies.** No linter exists for `.bat` natively, so structural checks
are done via the same Pester suite:

- `DatHex.Tests.ps1 → Describe 'Code Quality Testing'`: file starts with
  `@echo off`; `setlocal enabledelayedexpansion` is present (required
  since the script relies heavily on `!var!` expansion inside loops/`if`
  blocks); every `goto <label>` resolves to an actual `:<label>`
  definition (catches dead/typo'd jump targets); consistent line endings;
  UTF-8 codepage (`chcp 65001`) is set given the non-ASCII glyphs and
  Turkish characters used in output.

## 16. CI/CD Testing

**Applies.** `.github/workflows/tests.yml` runs on every push and pull
request against `main`:
- Installs Pester 5 on a `windows-latest` runner (required — batch/Pester
  needs a Windows host, no Linux runner substitute here).
- Runs `tests/DatHex.Tests.ps1` (the full static/security/unit suite) and
  publishes NUnit-format results as a build artifact.
- Deliberately **excludes** `DatHex.E2E.Tests.ps1` from CI — see §5 for
  why (no guaranteed elevation/winget/internet on hosted runners, and
  risk of hanging on an unattended interactive loop).

---

## Summary table

| # | Category | Applies? | Coverage |
|---|---|---|---|
| 1 | Functional QA | Yes | Automated + manual checklist |
| 2 | Unit Testing | Yes (adapted) | Automated |
| 3 | Component Testing | No | N/A — no components |
| 4 | Integration Testing | Yes (narrow) | Automated + manual |
| 5 | E2E Testing | Yes | Automated (opt-in, tagged `E2E`) |
| 6 | Security Testing | Yes — highest priority | Automated + manual |
| 7 | SEO Testing | No | N/A — no web presence |
| 8 | Performance Testing | Yes (narrow) | Automated |
| 9 | Accessibility Testing | Yes (adapted) | Automated + manual |
| 10 | Cross-Browser Testing | No | N/A — no browser |
| 11 | Responsive Testing | No (web sense) | Manual note only |
| 12 | Visual Regression Testing | No (pixel sense) | Covered indirectly by §1/§2 |
| 13 | API Testing | No | N/A — covered as winget integration (§4/§6) |
| 14 | Dependency Security | Yes | Automated + manual |
| 15 | Code Quality Testing | Yes | Automated |
| 16 | CI/CD Testing | Yes | GitHub Actions workflow |

## Running everything locally

```powershell
# Safe, no side effects, no elevation needed:
Invoke-Pester -Path .\tests\DatHex.Tests.ps1 -Output Detailed

# Opt-in, requires: elevated shell + winget + internet:
Invoke-Pester -Path .\tests\DatHex.E2E.Tests.ps1 -Output Detailed
```
