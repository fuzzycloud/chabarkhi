#!/usr/bin/env python3
"""Validate a release's pubspec version before any signing material is read."""
import os
from pathlib import Path
import re


def metadata(pubspec, ref_type='', ref_name=''):
    match = re.search(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+(?:-[A-Za-z0-9.-]+)?)\+([1-9][0-9]*)\s*$', pubspec, re.MULTILINE)
    if not match:
        raise ValueError('pubspec.yaml must contain version: major.minor.patch+positiveBuildNumber.')
    version, number = match.groups()
    if int(number) > 2100000000:
        raise ValueError('Android build number exceeds its supported limit.')
    if ref_type == 'tag' and ref_name != 'v' + version:
        raise ValueError('Release tag must match the version in pubspec.yaml: v' + version)
    return version, number


if __name__ == '__main__':
    try:
        version, number = metadata(Path('pubspec.yaml').read_text(), os.getenv('GITHUB_REF_TYPE', ''), os.getenv('GITHUB_REF_NAME', ''))
    except ValueError as error:
        raise SystemExit(str(error))
    print('version=' + version)
    print('build_number=' + number)
