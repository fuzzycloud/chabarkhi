#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p reports
flutter --version >reports/toolchain.txt
# Clear previous output so a failed test run cannot reuse an old green report.
rm -f reports/tests.jsonl coverage/lcov.info
if dart format --output=none --set-exit-if-changed lib test tool >reports/format.txt 2>&1; then
  format_status=0
else
  format_status=$?
fi
if flutter analyze --no-pub >reports/analysis.txt 2>&1; then
  analysis_status=0
else
  analysis_status=$?
fi
if python3 -m unittest discover -s tool/tests -v >reports/tooling-tests.txt 2>&1; then
  tooling_status=0
else
  tooling_status=$?
fi
if flutter test --no-pub --branch-coverage --reporter expanded \
  --file-reporter json:reports/tests.jsonl --dart-define=CAPTURE_DESIGN=true \
  >reports/tests.txt 2>&1; then
  test_status=0
else
  test_status=$?
fi
python3 - "$format_status" "$analysis_status" "$tooling_status" "$test_status" <<'PY'
import json
import sys
from pathlib import Path
names = ['Formatting', 'Static analysis', 'Tooling tests', 'Flutter tests']
Path('reports/check-status.json').write_text(json.dumps(dict(zip(names, map(int, sys.argv[1:])))))
PY
python3 tool/quality_report.py --min-line-coverage "${MIN_LINE_COVERAGE:-80}"
