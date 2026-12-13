# Checks, coverage, and reports

The **CI** workflow runs on pull requests and pushes to `master`. Releases call the same reusable checks before receiving signing material. Checks run with a read-only repository token and no signing secrets.

## Local equivalent

Use the Flutter version from `.flutter-version`, Python 3.11 or newer, and:

```sh
flutter pub get --enforce-lockfile
bash tool/ci_checks.sh
```

The script runs every check before returning its final result:

1. Dart formatting in check-only mode.
2. Flutter static analysis.
3. Python tests for report parsing, signing preparation, and release version validation.
4. Flutter tests with line and branch coverage, an additional JSON reporter, and actual widget screenshots.
5. Report generation and an **80% line coverage gate** across the app's `lib/` sources.

Coverage instrumentation must include every Dart source file in `lib/`. Missing coverage, an interrupted run, invalid test events, or a failed check fails the gate. An old LCOV file and old test events are removed before each run so a failed run cannot reuse them.

The GitHub checks job also builds an Android debug APK to check native compilation. Its log is attached to the reports artifact. The release job separately verifies signing and runtime permissions.

## Read a report

Locally, open `reports/index.html`. In GitHub Actions, download the **quality-reports** artifact from the run's summary, extract it, and open `index.html`. GitHub may require sign-in to download Actions artifacts. A tagged release also attaches the report archive publicly.

| File | Purpose |
| --- | --- |
| `index.html` | Check summary, per-file coverage, test outcomes, and preview gallery |
| `coverage/*.html` | Source with line numbers, execution counts, and hit/miss highlighting |
| `lcov.info` | Raw LCOV for editors and coverage tools |
| `junit.xml` | JUnit-compatible test results |
| `tests.jsonl` | Flutter's machine-readable test event stream |
| `summary.json` | Status, test count, coverage counts, threshold, commit, and failures |
| `format.txt`, `analysis.txt` | Formatting and analyzer output |
| `tests.txt`, `tooling-tests.txt` | Test logs |
| `toolchain.txt` | SDK version used for the checks |
| `android-debug-build.txt` | CI native build output, when that step runs |
| `screenshots/` | Phone, tablet, dark, editor, and empty-state renders |

Reports are uploaded even when checks fail. Actions artifacts are retained for 30 days; signed build artifacts for 90 days, subject to repository limits. Release attachments persist with the release. No private key or password belongs in any report.

Line coverage is a useful floor, not proof of correctness. Branch and function counts are included when the SDK emits them. The current suite tests SQLite replay, concurrency, rollback, history erasure, and app editing/recovery flows. Widget screenshots do not establish native frame performance or screen-reader usability. iOS compilation and real-device checks still require Xcode/hardware.

## Static documentation

```sh
python3 tool/build_site.py
python3 -m http.server 8000 --directory build/site
```

Open `http://localhost:8000/`. The build copies the bundled font and sample screenshot, and validates all local HTML links. The site sources are under `docs/site/`; generated output is ignored under `build/site/`.

## Workflow maintenance

Third-party actions are pinned to commit hashes with their major version in comments. Review action updates deliberately. `checks.yml` owns the common gate, `ci.yml` supplies pull-request/default-branch triggers, `release.yml` handles signing and tagged releases, and `pages.yml` publishes documentation. Do not introduce a `pull_request_target` path that executes untrusted code with signing secrets.
