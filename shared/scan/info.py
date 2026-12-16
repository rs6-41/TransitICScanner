import json
import re

FIELDS = ('logo', 'name', 'sortName', 'area', 'countryCode', 'prefectures',
          'regionOption', 'description', 'scannedDescription', 'searchWords')
TOKEN = re.compile(r'".*?(?<!\\)"|\bsampleDay\d+|(?<!\w)-?(?:0x[\da-fA-F]+|\d+(?:\.\d+)?)u?\b|\b(?:nil|null)\b')


def values(value):
    def parse(token):
        if token in ('nil', 'null'):
            return None
        if token.startswith('sampleDay'):
            return token
        token = token.removesuffix('u')
        return int(token, 16) if token.startswith('0x') else json.loads(token)
    return [parse(m[0]) for m in TOKEN.finditer(re.sub(r'(?m)^\s*//.*$', '', value))]


def decode(field, value):
    if field in ('area', 'regionOption'):
        return None if value in ('nil', 'null') else value.split('.')[-1]
    items = values(value)
    if field in ('countryCode', 'searchWords', 'prefectures') and items != [None]:
        return items
    item, = items
    return item


def encode(field, item, lang, old):
    if item is None:
        return 'nil' if lang == 'swift' else 'null'
    if field in ('area', 'regionOption'):
        prefix = 'AreaType' if field == 'area' else 'RegionType'
        if not re.fullmatch('[a-zA-Z]+', item):
            raise ValueError(item)
        return ('' if lang == 'swift' else prefix) + '.' + item
    if isinstance(item, list):
        contents = ', '.join(encode('', v, lang, '') for v in item)
        return 'listOf(' + contents + ')' if lang == 'kt' else '[' + contents + ']'
    if not isinstance(item, str) or any(ord(c) < 32 for c in item):
        raise ValueError(field)
    literal = json.dumps(item, ensure_ascii=False)
    if lang == 'kt':
        literal = literal.replace('$', '\\$')
    return 'String(localized: ' + literal + ')' if old.startswith('String(localized:') else literal


def metadata(block, lang, target=None):
    result = {}
    parts = re.split(r'(?m)^( +\w+(?: = |: ))', block)
    for i in range(1, len(parts), 2):
        field = parts[i].strip().split(' ')[0].rstrip(':')
        if field not in FIELDS:
            continue
        old = parts[i+1].strip().rstrip(',')
        result[field] = decode(field, old)
        if target is not None and target[field] != result[field]:
            parts[i+1] = parts[i+1].replace(old, encode(field, target[field], lang, old), 1)
    if set(result) != set(FIELDS):
        raise ValueError(set(FIELDS) - set(result))
    return result, ''.join(parts)


def sample_fields(block):
    clean = re.sub(r'(?m)^\s*//.*$', '', block)
    fields = re.findall(r'\b(\w+)(?: = |:)\s*(?:UInt32\()?(' + TOKEN.pattern + r')', clean)
    sample = {'history': []}
    row = sample
    for name, token in fields:
        if name == 'sample':
            return None
        if name == 'processType':
            row = {}
            sample['history'].append(row)
        row[name] = values(token)[0]
    return sample


def sample_literal(sample, lang, indent):
    kotlin = lang == 'kt'
    ark = lang == 'ets'
    null = 'nil' if lang == 'swift' else 'null'
    sep = ' = ' if kotlin else ': '
    if sample is None:
        return null

    def literal(key, value):
        if value is None:
            return null
        if key == 'date':
            if value not in ('sampleDay1', 'sampleDay2', 'sampleDay3'):
                raise ValueError(value)
            return value
        if isinstance(value, str):
            return encode('', value, lang, '')
        if kotlin and key in ('balance', 'amount'):
            return str(float(value))
        if kotlin and key in ('processType', 'processType4', 'lineIn', 'stationIn', 'lineOut', 'stationOut'):
            return str(value) + 'u'
        return json.dumps(value, allow_nan=False)

    def record(kind, pairs, level):
        left, right = ('{', '}') if ark else (kind + '(', ')')
        pad = indent * level
        return left + '\n' + ',\n'.join(pad + indent + k + sep + v for k, v in pairs) + '\n' + pad + right

    rows = []
    for history in sample['history']:
        valid = {'processType', 'processType4', 'date', 'balance', 'amount', 'lineIn', 'stationIn',
                 'lineOut', 'stationOut', 'transactionId', 'mappingID', 'responseOrder'}
        if set(history) - valid or next(iter(history)) != 'processType':
            raise ValueError('Expected processType first')
        rows.append(record('ResultHistory', [(k, literal(k, v)) for k, v in history.items()], 3))
    left, right = ('listOf(', ')') if kotlin else ('[', ']')
    body = ',\n'.join(indent * 3 + row for row in rows)
    history = left + ('\n' + body + '\n' + indent * 2 if rows else '') + right
    return record('ResultSample', [(k, literal(k, sample[k])) for k in ('balance', 'idm', 'type')]
                  + [('history', history)], 1)


def update(source, key, lang, data):
    start = source.index({'kt': 'val ', 'swift': 'let ', 'ets': 'export const '}[lang] + key
                         + (':' if lang == 'ets' else ' ='))
    end = source.index('\n}' if lang == 'ets' else '\n)', start)
    block = source[start:end]
    split = block.index('scanOption')
    head, tail = block[:split], block[split:]
    if set(data) != set(FIELDS) | {'sample'}:
        raise ValueError(key)
    head = metadata(head, lang, data)[1]
    match = re.search(r'(?m)^( +)sample(:| =)', tail)
    if not match:
        raise ValueError(key)
    if sample_fields(tail[match.start():]) != data['sample']:
        tail = tail[:match.end()] + ' ' + sample_literal(data['sample'], lang, match[1])
    output = source[:start] + head + tail + source[end:]
    if lang == 'ets':
        deps = {'RegionType': './Area', 'sampleDay': '../Result/ResultSample'}
        for symbol, path in deps.items():
            names = sorted(set(re.findall(r'\b' + symbol + r'\d*\b', head + tail)))
            if not names:
                continue
            pattern = r"(?m)^import \{ ([^}]+) \} from '" + re.escape(path) + r"'"
            existing = re.search(pattern, output)
            if existing:
                names = sorted(set(names) | set(existing[1].split(', ')))
            line = "import { " + ', '.join(names) + " } from '" + path + "'"
            output = re.sub(pattern, line, output) if existing else line + '\n' + output
    return output
