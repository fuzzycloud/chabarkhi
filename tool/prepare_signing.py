#!/usr/bin/env python3
"""Decode CI signing material into the runner temp directory, never the checkout."""
import base64
import binascii
import os
from pathlib import Path
import sys


def prepare(environment):
    required = ('ANDROID_KEYSTORE_BASE64', 'ANDROID_KEYSTORE_PASSWORD', 'ANDROID_KEY_ALIAS', 'ANDROID_KEY_PASSWORD', 'RUNNER_TEMP')
    missing = [name for name in required if not environment.get(name)]
    if missing:
        raise ValueError('Missing release signing configuration: ' + ', '.join(missing))
    try:
        data = base64.b64decode(''.join(environment['ANDROID_KEYSTORE_BASE64'].split()), validate=True)
    except (ValueError, binascii.Error) as error:
        raise ValueError('ANDROID_KEYSTORE_BASE64 is not valid base64.') from error
    if not data:
        raise ValueError('The decoded keystore is empty.')
    directory = Path(environment['RUNNER_TEMP']) / 'chabarkhi-signing'
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    directory.chmod(0o700)
    destination = directory / 'release.jks'
    descriptor = os.open(destination, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(descriptor, 'wb') as file:
        file.write(data)
    return destination


if __name__ == '__main__':
    try:
        prepare(os.environ)
    except (ValueError, OSError) as error:
        print(str(error), file=sys.stderr)
        raise SystemExit(1)
    print('Release keystore prepared in the protected runner temp directory.')
