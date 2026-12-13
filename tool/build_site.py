#!/usr/bin/env python3
"""Build a static, script-free documentation site and check its local links."""
import argparse
from html.parser import HTMLParser
from pathlib import Path
import shutil
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]


class Links(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []

    def handle_starttag(self, tag, attributes):
        for key, value in attributes:
            if key in ('href', 'src') and value:
                self.links.append(value)


def build(destination):
    destination = destination.resolve()
    if destination in (ROOT, ROOT / 'build') or not destination.is_relative_to(ROOT / 'build'):
        raise ValueError('Site output must be a subdirectory of this repository’s build/ directory.')
    if destination.exists():
        shutil.rmtree(destination)
    shutil.copytree(ROOT / 'docs/site', destination)
    assets = destination / 'assets'
    assets.mkdir()
    for name in ['Manrope.ttf', 'OFL.txt']:
        shutil.copy2(ROOT / 'assets/fonts' / name, assets / name)
    shutil.copy2(ROOT / 'docs/screenshots/phone.png', assets / 'phone.png')
    (destination / '.nojekyll').write_text('')
    validate_links(destination)
    print('Static documentation built; all local HTML links resolve.')


def validate_links(destination):
    for source in destination.rglob('*.html'):
        parser = Links()
        parser.feed(source.read_text())
        for link in parser.links:
            url = urlsplit(link)
            if url.scheme or url.netloc or not url.path:
                continue
            target = (source.parent / unquote(url.path)).resolve()
            if not target.is_relative_to(destination):
                raise ValueError(f'Link escapes the site: {source}: {link}')
            if target.is_dir():
                target /= 'index.html'
            if not target.is_file():
                raise ValueError(f'Broken local link: {source}: {link}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--output', default='build/site')
    build(ROOT / parser.parse_args().output)
