import argparse
import info
import protocols
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DIRECTORIES = {
    'swift': ROOT / 'iOS/TransitICScanner/TransitICScanner/CardDefine/',
    'kt': ROOT / 'Android/app/src/main/java/com/rs6apps/TransitICScanner/CardDefine/',
    'ets': ROOT / 'HarmonyOS/TransitICScanner/entry/src/main/ets/CardDefine/',
}
FIELDS = {'nameShort', 'scanType', 'pollingOption', 'felicaSystemCodes',
          'historyCount', 'currencyType', 'converter'}


def unique(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f'Duplicate key: {key}')
        result[key] = value
    return result


def validate(cards):
    if not cards:
        raise ValueError('Empty catalog')
    for key, card in cards.items():
        if not re.fullmatch(r'[a-z][A-Za-z0-9_]*', key) or set(card) != FIELDS:
            raise ValueError(f'Invalid ID or fields: {key}')
        codes = card['felicaSystemCodes']
        if card['pollingOption'] == 'iso18092':
            if (not isinstance(codes, list) or not codes
                    or not all(re.fullmatch('[0-9A-F]{4}', code) for code in codes)
                    or len(set(codes)) != len(codes)):
                raise ValueError(f'Invalid FeliCa codes: {key}')
        elif card['pollingOption'] != 'iso14443' or codes is not None:
            raise ValueError(f'Invalid polling option: {key}')
        if (card['scanType'] != 'nfc' or type(card['historyCount']) is not int
                or not 0 <= card['historyCount'] <= 2147483647
                or card['converter'] not in cards
                or card['currencyType'] not in {'jpy', 'rmb', 'hkd', 'ntd', 'krw', 'usd', 'idr', 'sgd'}
                or not re.fullmatch(r'[A-Za-z0-9_.]+', card['nameShort'])):
            raise ValueError(f'Invalid scan settings: {key}')


def render(key, card, lang):
    def enum(name, value):
        return ('' if lang == 'swift' else name) + '.' + value

    polling = enum('PollingOption', card['pollingOption'])
    codes = card['felicaSystemCodes']
    systems = 'nil' if lang == 'swift' else 'null'
    if codes:
        items = ', '.join(map(json.dumps, codes))
        systems = f'listOf({items})' if lang == 'kt' else f'[{items}]'
    return {
        'id': enum('CardID', key),
        'nameShort': json.dumps(card['nameShort']),
        'scanType': enum('ScanType', card['scanType']),
        'pollingOption': f'setOf({polling})' if lang == 'kt' else f'[{polling}]',
        'felicaSystemCodes': systems,
        'historyCount': str(card['historyCount']),
        'currencyType': enum('CurrencyType', card['currencyType']),
        'converter': enum('ConverterType', card['converter']),
    }


def update(source, key, card, lang):
    declaration = {'swift': f'let {key} = CardInfo(', 'kt': f'val {key} = CardInfo(',
                   'ets': f'export const {key}: CardInfo = {{'}[lang]
    if source.count(declaration) != 1:
        raise ValueError(f'Expected one declaration: {key}.{lang}')
    start = source.index(declaration)
    header = {'swift': 'scanOption: ScanOption(', 'kt': 'scanOption = ScanOption(',
              'ets': 'scanOption: {'}[lang]
    segment = source[start:].split('\n}', 1)[0].split('\n)', 1)[0]
    if segment.count(header) != 1:
        raise ValueError(f'Expected one ScanOption: {key}.{lang}')
    start += segment.index(header) + len(header)
    end = source.index('\n  },' if lang == 'ets' else '\n    ),', start)
    block = source[start:end]
    separator = ' = ' if lang == 'kt' else ': '
    for field, value in render(key, card, lang).items():
        pattern = rf'^( +{field}{separator})([^/\n]+?)(,?)$'
        block, count = re.subn(pattern, lambda m: m[1] + value + m[3], block, flags=re.M)
        if count != 1:
            raise ValueError(f'Unexpected field: {key}.{lang} {field}')
    return source[:start] + block + source[end:]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    cards = json.loads(Path(__file__).with_name('cards.json').read_text(encoding='utf-8'),
                       object_pairs_hook=unique)
    validate(cards)
    metadata = json.loads(Path(__file__).with_name('info.json').read_text(encoding='utf-8'),
                          object_pairs_hook=unique)
    if set(metadata) != set(cards):
        raise ValueError('CardInfo and scan IDs differ')
    specs = json.loads(Path(__file__).with_name('protocols.json').read_text(encoding='utf-8'),
                       object_pairs_hook=unique)
    protocols.validate(specs, cards)
    files = {}
    for lang, directory in DIRECTORIES.items():
        files[directory / ('CardProtocols.' + lang)] = protocols.generate(lang, specs)
        paths = directory.glob('*/*.swift' if lang == 'swift' else '*.' + lang)
        found = set()
        for path in paths:
            text = path.read_text(encoding='utf-8')
            ids = re.findall(r'scanOption(?: = |: )(?:ScanOption\(|\{)\s*id(?: = |: )(?:CardID)?\.(\w+),\s*nameShort[^\n]*\s*scanType(?: = |: )(?:ScanType)?\.nfc,', text)
            for key in ids:
                if key in found or key not in cards:
                    raise ValueError(f'Duplicate or unregistered NFC card: {key}.{lang}')
                found.add(key)
                text = info.update(text, key, lang, metadata[key])
                text = update(text, key, cards[key], lang)
            if ids:
                files[path] = text
        if found != set(cards):
            raise ValueError(f'Missing {lang} definitions: {sorted(set(cards) - found)}')
    changes = [p for p, content in files.items() if not p.exists() or p.read_text(encoding='utf-8') != content]
    for path in changes:
        print(path.relative_to(ROOT))
        if not args.check:
            path.write_text(files[path], encoding='utf-8')
    if args.check and changes:
        raise SystemExit('Run python3 shared/scan/sync.py')
    print(f'{len(cards)} NFC cards x {len(DIRECTORIES)} platforms, {len(changes)} files changed')


if __name__ == '__main__':
    main()
