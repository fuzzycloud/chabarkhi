#!/usr/bin/env python3
"""Build self-contained HTML/JUnit reports from Flutter's real test and LCOV data."""
import argparse
import hashlib
import html
import json
import os
from pathlib import Path
import shutil
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
STYLE = """body{font:16px/1.6 system-ui,sans-serif;color:#26352e;background:#f7f8fa;margin:0}
main{max-width:1100px;margin:auto;padding:40px 24px}a{color:#285d42;text-underline-offset:3px}
h1{letter-spacing:-1px}table{border-collapse:collapse;width:100%;background:white}
th,td{text-align:left;border-bottom:1px solid #dce4df;padding:10px;vertical-align:top}
.passed{color:#23603c}.failed{color:#a12929}.hit{background:#e5f2e9}.miss{background:#fde9e7}
.code{font:13px/1.7 ui-monospace,monospace;white-space:pre-wrap;overflow-wrap:anywhere}
nav{display:flex;gap:20px;flex-wrap:wrap}.muted{color:#53635a}.scroll{overflow:auto}
img{max-width:260px;height:auto;border:1px solid #dce4df;border-radius:12px}
"""


def page(title, body):
    return (f'<!doctype html><html lang="en"><meta charset="utf-8">'
            f'<meta name="viewport" content="width=device-width,initial-scale=1">'
            f'<title>{html.escape(title)} · Chabarkhi</title><style>{STYLE}</style>'
            f'<main>{body}</main></html>')


def parse_lcov(text, root=ROOT):
    records = {}
    current = None
    for line in text.splitlines():
        if line.startswith('SF:'):
            raw = Path(line[3:])
            resolved = (root / raw).resolve() if not raw.is_absolute() else raw.resolve()
            try:
                name = resolved.relative_to(root.resolve()).as_posix()
            except ValueError:
                current = None
                continue
            current = records.setdefault(name, {'lines': {}, 'branches': {}, 'functions': {}}) if name.startswith('lib/') else None
        elif current is not None and line.startswith('DA:'):
            number, count, *_ = line[3:].split(',')
            number = int(number)
            current['lines'][number] = current['lines'].get(number, 0) + int(count)
        elif current is not None and line.startswith('BRDA:'):
            number, block, branch, count = line[5:].split(',')
            key = (number, block, branch)
            current['branches'][key] = current['branches'].get(key, 0) + (0 if count == '-' else int(count))
        elif current is not None and line.startswith('FNDA:'):
            count, name = line[5:].split(',', 1)
            current['functions'][name] = current['functions'].get(name, 0) + int(count)
        elif line == 'end_of_record':
            current = None
    return records


def parse_tests(text):
    names, errors, finished = {}, {}, []
    complete = False
    for line in text.splitlines():
        if not line.strip():
            continue
        event = json.loads(line)
        kind = event.get('type')
        if kind == 'testStart':
            names[event['test']['id']] = event['test']['name']
        elif kind == 'error':
            errors.setdefault(event.get('testID'), []).append(event.get('error', '') + '\n' + event.get('stackTrace', ''))
        elif kind == 'testDone' and not event.get('hidden', False):
            finished.append({'name': names.get(event['testID'], str(event['testID'])),
                             'result': event['result'], 'skipped': event.get('skipped', False),
                             'error': '\n'.join(errors.get(event['testID'], []))})
        elif kind == 'done':
            complete = event.get('success') is True
    return finished, complete


def metric(records, kind):
    values = [count for record in records.values() for count in record[kind].values()]
    return sum(count > 0 for count in values), len(values)


def ratio(hit, total):
    return f'{100 * hit / total:.1f}%' if total else 'Not collected'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--min-line-coverage', type=float, default=80)
    args = parser.parse_args()
    if not 0 <= args.min_line_coverage <= 100:
        parser.error('Coverage threshold must be between 0 and 100.')
    output = ROOT / 'reports'
    output.mkdir(exist_ok=True)
    problems = []
    try:
        statuses = json.loads((output / 'check-status.json').read_text())
        if not statuses or any(not isinstance(value, int) or value != 0 for value in statuses.values()):
            problems.append('One or more quality checks failed. Read the attached logs.')
    except (OSError, ValueError):
        statuses = {}
        problems.append('Check status is missing or invalid.')
    try:
        tests, complete = parse_tests((output / 'tests.jsonl').read_text())
        if not complete or not tests or any(test['result'] != 'success' and not test['skipped'] for test in tests):
            problems.append('Tests failed, were interrupted, or did not produce complete results.')
    except (OSError, ValueError, KeyError):
        tests, complete = [], False
        problems.append('Machine-readable test results are missing or invalid.')
    try:
        lcov = ROOT / 'coverage/lcov.info'
        records = parse_lcov(lcov.read_text())
        shutil.copyfile(lcov, output / 'lcov.info')
    except (OSError, ValueError):
        records = {}
        problems.append('Coverage data is missing or invalid.')
    hit, total = metric(records, 'lines')
    percent = 100 * hit / total if total else 0
    if not total or percent < args.min_line_coverage:
        problems.append(f'Line coverage {percent:.1f}% is below the {args.min_line_coverage:g}% gate, or no lines were measured.')
    sources = {file.relative_to(ROOT).as_posix() for file in (ROOT / 'lib').rglob('*.dart')}
    missing = sorted(sources - records.keys())
    if missing:
        problems.append('No coverage instrumentation for: ' + ', '.join(missing))

    junit = ET.Element('testsuite', name='Chabarkhi Flutter tests', tests=str(len(tests) + int(not complete)), errors=str(int(not complete)),
                       failures=str(sum(test['result'] != 'success' and not test['skipped'] for test in tests)),
                       skipped=str(sum(test['skipped'] for test in tests)))
    for test in tests:
        case = ET.SubElement(junit, 'testcase', name=test['name'])
        if test['skipped']:
            ET.SubElement(case, 'skipped')
        elif test['result'] != 'success':
            ET.SubElement(case, 'failure').text = test['error']
    if not complete:
        case = ET.SubElement(junit, 'testcase', name='Test runner result')
        ET.SubElement(case, 'error', message='The test run did not complete successfully.')
    ET.ElementTree(junit).write(output / 'junit.xml', encoding='utf-8', xml_declaration=True)

    detail = output / 'coverage'
    detail.mkdir(exist_ok=True)
    rows = []
    for name, record in sorted(records.items()):
        file_hit = sum(count > 0 for count in record['lines'].values())
        file_total = len(record['lines'])
        target = hashlib.sha256(name.encode()).hexdigest()[:16] + '.html'
        rows.append(f'<tr><td><a href="coverage/{target}">{html.escape(name)}</a></td>'
                    f'<td>{file_hit}/{file_total}</td><td>{ratio(file_hit, file_total)}</td></tr>')
        source = ROOT / name
        # A valid LCOV source must resolve inside this checkout before it is read.
        if source.is_file() and source.resolve().is_relative_to(ROOT):
            lines = []
            for number, text in enumerate(source.read_text().splitlines(), 1):
                count = record['lines'].get(number)
                css = '' if count is None else 'hit' if count else 'miss'
                lines.append(f'<tr class="{css}"><td>{number}</td><td>{"—" if count is None else count}</td>'
                             f'<td class="code">{html.escape(text)}</td></tr>')
            (detail / target).write_text(page(name, '<a href="../index.html">Back to report</a>'
                f'<h1>{html.escape(name)}</h1><p>Green lines were hit; red lines were not. Uninstrumented lines have no count.</p>'
                '<div class="scroll"><table><tr><th>Line</th><th>Hits</th><th>Source</th></tr>' + ''.join(lines) + '</table></div>'))

    check_rows = ''.join(f'<tr><td>{html.escape(name)}</td><td>{"Passed" if code == 0 else "Failed"}</td></tr>' for name, code in statuses.items())
    test_rows = ''.join(f'<tr><td>{html.escape(test["name"])}</td><td>{"Skipped" if test["skipped"] else html.escape(test["result"])}</td></tr>' for test in tests)
    metrics = ''.join(f'<li>{label}: {ratio(*metric(records, kind))} ({metric(records, kind)[0]}/{metric(records, kind)[1]})</li>'
                      for label, kind in [('Lines', 'lines'), ('Branches', 'branches'), ('Functions', 'functions')])
    status = 'Passed' if not problems else 'Failed'
    summary = {'status': status, 'tests': len(tests), 'complete': complete, 'line_coverage': round(percent, 2),
               'line_threshold': args.min_line_coverage,
               'coverage': {kind: {'covered': metric(records, kind)[0], 'total': metric(records, kind)[1]}
                            for kind in ['lines', 'branches', 'functions']}, 'missing_instrumentation': missing,
               'checks': statuses, 'problems': problems, 'commit': os.getenv('GITHUB_SHA', 'local')}
    (output / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
    screenshot_source = ROOT / 'docs/screenshots'
    if screenshot_source.is_dir():
        shutil.copytree(screenshot_source, output / 'screenshots', dirs_exist_ok=True)
    pictures = ''.join(f'<a href="screenshots/{name}.png"><img src="screenshots/{name}.png" alt="{name.title()} design preview" loading="lazy"></a> '
                       for name in ['phone', 'tablet', 'dark', 'editor', 'empty'] if (output / 'screenshots' / f'{name}.png').exists())
    failures = ''.join(f'<li>{html.escape(problem)}</li>' for problem in problems)
    links = ' · '.join(f'<a href="{filename}">{label}</a>' for filename, label in [
        ('junit.xml', 'JUnit XML'), ('tests.jsonl', 'Raw test events'), ('lcov.info', 'LCOV'),
        ('format.txt', 'Formatting log'), ('analysis.txt', 'Analysis log'), ('tests.txt', 'Test log'),
        ('tooling-tests.txt', 'Tooling test log'), ('summary.json', 'JSON summary')])
    (output / 'index.html').write_text(page('Quality report', f'<h1>Chabarkhi quality report</h1>'
        f'<h2 class="{status.lower()}">{status}</h2><p>Commit: {html.escape(summary["commit"])}</p><ul>{failures}</ul>'
        f'<nav>{links}</nav><h2>Checks</h2><table>{check_rows}</table>'
        f'<h2>Coverage</h2><p>Line gate: {args.min_line_coverage:g}%. Coverage is limited to this app’s lib/ sources, not its dependencies.</p>'
        f'<ul>{metrics}</ul><table><tr><th>Source</th><th>Covered lines</th><th>Coverage</th></tr>{"".join(rows)}</table>'
        f'<h2>Tests ({len(tests)})</h2><table>{test_rows}</table><h2>Design previews</h2>{pictures}'))
    markdown = f'## Chabarkhi quality: {status}\n\n- Tests: {len(tests)}\n- Line coverage: {percent:.1f}% (gate {args.min_line_coverage:g}%)\n'
    markdown += '\n'.join(f'- {problem}' for problem in problems) + '\n\nDownload the **quality-reports** artifact and open `index.html` for the complete report.\n'
    if os.getenv('GITHUB_STEP_SUMMARY'):
        with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as file:
            file.write(markdown)
    print(markdown)
    return 1 if problems else 0


if __name__ == '__main__':
    raise SystemExit(main())
