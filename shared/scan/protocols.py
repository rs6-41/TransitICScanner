import re


def field(spec, size):
    parts = spec.split(':')
    offset = int(parts[0])
    width = int(parts[1]) if len(parts) > 1 else 1
    mode = parts[2] if len(parts) > 2 else 'be'
    if len(parts) > 3 or mode not in ('be', 'le', 'sbe', 'sle', 'bcd'):
        raise ValueError(spec)
    if not 1 <= width <= 4 or offset < 0 or offset + width > size:
        raise ValueError(spec)
    indices = list(range(offset, offset + width))
    return (indices[::-1] if mode.endswith('le') else indices), mode


def validate(protocols, cards):
    if set(protocols) != {c['converter'] for c in cards.values()}:
        raise ValueError('Missing or unknown protocol')
    for key, spec in protocols.items():
        if set(spec) - {'services', 'commands', 'records', 'files'}:
            raise ValueError(key)
        if any(type(n) is not int or not 0 <= n <= 255 for n in spec.get('files', {}).values()):
            raise ValueError(key)
        if ('services' in spec) != (cards[key]['pollingOption'] == 'iso18092'):
            raise ValueError(key)
        for collection in spec.values():
            for name in collection:
                if not re.fullmatch('[a-z][a-zA-Z0-9]*', name):
                    raise ValueError(name)
        for name, (code, start, count, batch) in spec.get('services', {}).items():
            if not all(type(v) is int for v in (start, count, batch)):
                raise ValueError(name)
            if not re.fullmatch('[0-9A-F]{4}', code) or not (0 <= start < start + count <= 256 and 1 <= batch <= 10):
                raise ValueError(code)
            if name == 'history' and any(c['historyCount'] > count for c in cards.values() if c['converter'] == key):
                raise ValueError(key + ' history overflow')
        for header, data, le in spec.get('commands', {}).values():
            if not re.fullmatch('[0-9A-F]{8}', header) or not re.fullmatch('(?:[A-F0-9]{2}){0,255}', data):
                raise ValueError(header)
            if type(le) is not int or not 1 <= le <= 256:
                raise ValueError(le)
        for size, fields in spec['records'].values():
            if type(size) is not int or size < 1:
                raise ValueError(size)
            for name, value in fields.items():
                if not re.fullmatch('[a-z][a-zA-Z0-9]*', name):
                    raise ValueError(name)
                field(value, size)


def class_name(key):
    return key[:1].upper() + key[1:] + 'Protocol'


def constants(spec):
    for name, (code, start, count, batch) in spec.get('services', {}).items():
        yield name + 'Service', bytes.fromhex(code)[::-1]
        yield name + 'Start', start
        yield name + 'Count', count
        yield name + 'Batch', batch
    for name, (header, data, le) in spec.get('commands', {}).items():
        yield name + 'Header', bytes.fromhex(header)
        yield name + 'Payload', bytes.fromhex(data)
        yield name + 'Le', le
    for name, value in spec.get('files', {}).items():
        yield name + 'File', value


def declaration(lang, name, value):
    binary = isinstance(value, bytes)
    body = ', '.join(f'0x{x:02X}' for x in value) if binary else str(value)
    if lang == 'swift':
        if binary and len(body) > 70:
            return f'static let {name}: [UInt8] = [\n        {body},\n    ]'
        return f'static let {name}: [UInt8] = [{body}]' if binary else f'static let {name} = {body}'
    if lang == 'kt':
        return f'val {name}: IntArray get() = intArrayOf({body})' if binary else f'const val {name} = {body}'
    return f'static get {name}(): number[] {{ return [{body}] }}' if binary else f'static readonly {name}: number = {body}'


def decoder(lang, name, size, fields):
    swift = lang == 'swift'
    kotlin = lang == 'kt'
    if swift:
        lines = [f'static func {name}(_ b: [UInt8]) -> [String: Int]? {{',
                 f'    guard b.count >= {size} else {{ return nil }}', '    var result: [String: Int] = [:]']
    elif kotlin:
        lines = [f'fun {name}(b: ByteArray): Map<String, Long>? {{',
                 f'    if (b.size < {size}) return null', '    val result = mutableMapOf<String, Long>()']
    else:
        lines = [f'static {name}(b: Uint8Array): Map<string, number> | null {{',
                 f'    if (b.length < {size}) {{ return null }}', '    const result = new Map<string, number>()']

    outputs = {}

    def put(key, expr):
        if swift:
            if len(expr) > 95 and ' ? ' in expr:
                condition, rest = expr.split(' ? ', 1)
                local(key + 'Condition', condition)
                expr = key + 'Condition ? ' + rest
            outputs[key] = expr
            return
        lines.append(f'    result["{key}"] = {expr}' if swift or kotlin else f'    result.set("{key}", {expr})')

    def byte(index):
        if swift:
            return f'Int(b[{index}])'
        return f'(b[{index}].toLong() and 255L)' if kotlin else f'b[{index}]'

    def local(key, expr):
        keyword = 'let' if swift else 'val' if kotlin else 'const'
        lines.append(f'    {keyword} {key} = {expr}')

    def either(condition, yes, no):
        return f'if ({condition}) {yes} else {no}' if kotlin else f'{condition} ? {yes} : {no}'

    for key, spec in fields.items():
        indices, mode = field(spec, size)
        chunks = []
        for index in indices:
            part = byte(index)
            if mode == 'bcd':
                hi = f'Math.floor({part} / 16)' if lang == 'ets' else f'{part} / 16'
                part = f'({hi} * 10 + {part} % 16)'
            chunks.append(part)
        base = 100 if mode == 'bcd' else 256
        expr = chunks[0]
        for chunk in chunks[1:]:
            expr = f'({expr} * {base} + {chunk})'
        if swift and len(expr) > 85:
            for i, chunk in enumerate(chunks):
                local(f'{key}Part{i}', chunk if i == 0 else f'{key}Part{i - 1} * {base} + {chunk}')
            expr = f'{key}Part{len(chunks) - 1}'
        if mode.startswith('s'):
            local(key + 'Bits', expr)
            modulus = 256 ** len(indices)
            expr = either(f'{key}Bits >= {modulus // 2}', f'{key}Bits - {modulus}', key + 'Bits')
        local(key, expr)
        put(key, key)
    if 'packedDate' in fields:
        put('year', '2000 + (packedDate shr 9)' if kotlin else '2000 + (packedDate >> 9)')
        put('month', '(packedDate shr 5) and 15L' if kotlin else '(packedDate >> 5) & 15')
        put('day', 'packedDate and 31L' if kotlin else 'packedDate & 31')
    if 'stamp' in fields:
        local('md', 'stamp shr 12' if kotlin else 'stamp >> 12')
        local('hm', 'stamp and 4095L' if kotlin else 'stamp & 4095')
        for key, part in [('month', 'md'), ('hour', 'hm')]:
            put(key, f'Math.floor({part} / 100)' if lang == 'ets' else f'{part} / 100')
        put('day', 'md % 100')
        put('minute', 'hm % 100')
    if 'sequence' in fields:
        put('transactionId', '100000 + sequence')
        suffix = 'L' if kotlin else ''
        negative = f'processType == 6{suffix} || processType == 9{suffix}'
        positive = f'processType == 1{suffix} || processType == 2{suffix}'
        put('amountCents', either(negative, '-rawAmount', '(' + either(positive, 'rawAmount', '0' + suffix) + ')'))
    if 'tripId' in fields:
        put('transactionId', '200000 + tripId')
        suffix = 'L' if kotlin else ''
        put('amountCents', either(f'processType == 4{suffix} || processType == 6{suffix}', '-rawAmount', '0' + suffix))
    if 'mappingCode' in fields:
        suffix = 'L' if kotlin else ''
        signs = ' || '.join(f'processType == {x}{suffix}' for x in (72, 73, 81, 84))
        if swift:
            signs = '[72, 73, 81, 84].contains(processType)'
        put('amount', either('processType <= 21 || ' + signs, '-rawAmount', 'rawAmount'))
    if 'gate' in fields:
        put('amount', either('processType == 1L' if kotlin else 'processType == 1', 'rawAmount', '-rawAmount'))
    if 'raw' in fields:
        put('balanceTenths', either('raw >= 500', 'raw - 500', '0L' if kotlin else '0'))
    if 'fareCents' in fields:
        put('amountCents', '-fareCents')
    if swift:
        kind = name[0].upper() + name[1:] + 'Fields'
        head = [f'struct {kind} {{'] + [f'    let {k}: Int' for k in outputs] + ['}', '']
        lines[0] = lines[0].replace('[String: Int]', kind)
        lines.pop(2)
        lines += [f'    return {kind}(']
        lines += [f'        {k}: {expr},' for k, expr in outputs.items()]
        lines[-1] = lines[-1].rstrip(',')
        return head + lines + ['    )', '}']
    lines.extend(['    return result', '}'])
    return lines


def generate(lang, protocols):
    lines = ['package com.rs6apps.TransitICScanner', ''] if lang == 'kt' else []
    prefix = {'kt': 'internal object', 'swift': 'nonisolated enum', 'ets': 'export class'}[lang]
    lines += APDU[lang].splitlines() + ['']
    for key, spec in protocols.items():
        lines.append(f'{prefix} {class_name(key)} {{')
        lines.extend('    ' + declaration(lang, k, v) for k, v in constants(spec))
        for service in spec.get('services', {}):
            if lang == 'swift':
                lines.extend([
                    f'    static func {service}Blocks(_ limit: Int) -> [[[UInt8]]] {{',
                    f'        let count = min(max(0, limit), {service}Count)',
                    f'        return stride(from: 0, to: count, by: {service}Batch).map {{ start in',
                    f'            (start..<min(start + {service}Batch, count)).map {{ [UInt8(0x80), UInt8({service}Start + $0)] }}',
                    '        }', '    }'])
            elif lang == 'kt':
                lines.extend([
                    f'    fun {service}Blocks(limit: Int): List<List<ByteArray>> =',
                    f'        (0 until limit.coerceIn(0, {service}Count)).map {{',
                    f'            byteArrayOf(0x80.toByte(), ({service}Start + it).toByte())',
                    f'        }}.chunked({service}Batch)'])
            else:
                ref = class_name(key) + '.' + service
                lines.extend([
                    f'    static {service}Blocks(limit: number): Uint8Array[][] {{',
                    '        const chunks: Uint8Array[][] = []',
                    f'        const count = Math.min(Math.floor(limit), {ref}Count)',
                    '        for (let i = 0; i < count; i++) {',
                    f'            if (i % {ref}Batch === 0) {{ chunks.push([]) }}',
                    f'            chunks[chunks.length - 1].push(new Uint8Array([128, {ref}Start + i]))',
                    '        }', '        return chunks', '    }'])
        for name, (size, fields) in spec['records'].items():
            lines.append('')
            lines.extend(('    ' + line).rstrip() for line in decoder(lang, name, size, fields))
        lines.extend(['}', ''])
    return '\n'.join(lines)


APDU = {
    'swift': '''nonisolated enum TransitAPDU {
    static func encode(_ header: [UInt8], payload: [UInt8], le: Int) -> [UInt8]? {
        guard header.count == 4, payload.count <= 255, (1...256).contains(le) else { return nil }
        var bytes = header
        if !payload.isEmpty {
            bytes.append(UInt8(payload.count))
            bytes.append(contentsOf: payload)
        }
        bytes.append(UInt8(le % 256))
        return bytes
    }
}''',
    'kt': '''internal object TransitAPDU {
    fun encode(header: IntArray, payload: IntArray, le: Int): ByteArray? {
        if (header.size != 4 || payload.size > 255 || le !in 1..256) return null
        if (header.any { it !in 0..255 } || payload.any { it !in 0..255 }) return null
        val size = if (payload.isEmpty()) intArrayOf() else intArrayOf(payload.size)
        return (header + size + payload + le).map { it.toByte() }.toByteArray()
    }
}''',
    'ets': '''export class TransitAPDU {
    static encode(header: number[], payload: number[], le: number): Uint8Array | null {
        if (header.length !== 4 || payload.length > 255 || !Number.isInteger(le) || le < 1 || le > 256) {
            return null
        }
        if (header.concat(payload).some((n: number) => !Number.isInteger(n) || n < 0 || n > 255)) {
            return null
        }
        const size: number[] = payload.length === 0 ? [] : [payload.length]
        return new Uint8Array(header.concat(size, payload, [le % 256]))
    }
}'''
}
