import { readFileSync } from 'node:fs'
import { stripTypeScriptTypes } from 'node:module'
import assert from 'node:assert/strict'

const root = new URL('../../HarmonyOS/TransitICScanner/entry/src/main/ets/CardDefine/', import.meta.url)
const source = readFileSync(new URL('CardProtocols.ets', root), 'utf8')
const moduleFrom = text => import('data:text/javascript;base64,' + Buffer.from(stripTypeScriptTypes(text)).toString('base64'))
const api = await moduleFrom(source)
const specs = JSON.parse(readFileSync(new URL('protocols.json', import.meta.url)))
const cards = JSON.parse(readFileSync(new URL('cards.json', import.meta.url)))
const history = readFileSync(new URL('CardHistory.ets', root), 'utf8').replace(/^import .*$/gm, '')
const ids = Object.fromEntries(Object.keys(cards).map(key => [key, key]))
const { decodeCardHistory } = await moduleFrom(source + '\nconst CardID = ' + JSON.stringify(ids) + '\n' + history)
const bytes = hex => new Uint8Array(Buffer.from(hex, 'hex'))
let count = 0
for (const [name, spec] of Object.entries(specs)) {
  const card = api[name[0].toUpperCase() + name.slice(1) + 'Protocol']
  for (const [record, [size]] of Object.entries(spec.records)) {
    assert.equal(card[record](new Uint8Array(size - 1)), null)
    assert.ok(card[record](new Uint8Array(size)) instanceof Map)
    count++
  }
  for (const [service, [code, start, limit, batch]] of Object.entries(spec.services ?? {})) {
    assert.deepEqual(card[service + 'Service'], [...bytes(code)].reverse())
    const blocks = card[service + 'Blocks'](999)
    assert.equal(blocks.length, Math.ceil(limit / batch))
    assert.deepEqual(blocks.flat().map(b => [...b]), Array.from({ length: limit }, (_, i) => [128, start + i]))
    assert.equal(card[service + 'Blocks'](0).length, 0)
  }
  for (const [cmd, [header, payload, le]] of Object.entries(spec.commands ?? {})) {
    assert.deepEqual(card[cmd + 'Header'], [...bytes(header)])
    assert.deepEqual(card[cmd + 'Payload'], [...bytes(payload)])
    assert.equal(card[cmd + 'Le'], le)
  }
}
const sample = bytes('00160000342101020304341200010200')
for (const id of ['jpIC', 'jpIC_icsca', 'jpIC_IruCa', 'jpIC_SAPICA', 'jpOKICA']) {
  const row = decodeCardHistory(id, sample)
  assert.equal(row.date.getFullYear(), 2026)
  assert.equal(row.balance, 4660)
  assert.equal(row.transactionId, 258)
  assert.equal(row.stationOut, 4)
  assert.equal(decodeCardHistory(id, new Uint8Array(16)), null)
}
const kr = new Uint8Array(46)
kr.set(bytes('20261216123045'), 26)
assert.equal(decodeCardHistory('krOneCard', kr).date.getSeconds(), 45)
assert.equal(api.TwICashProtocol.balance(bytes('FEFFFFFF')).get('balance'), -2)
assert.equal(api.UsClipperProtocol.balance(bytes('00'.repeat(18) + 'FF9C')).get('balanceCents'), -100)
assert.equal(api.SpEZLinkProtocol.history(bytes('01FFFFFF' + '00'.repeat(12))).get('amountCents'), -1)
assert.equal(api.HkOctopusProtocol.balance(bytes('00000258')).get('balanceTenths'), 100)
assert.equal(api.IdKAIProtocol.history(bytes('01000000000012345678000002010203')).get('amount'), -4660)
const cn = new Uint8Array(23)
cn.set([123, 6], 8)
assert.equal(api.CnTunionProtocol.transaction(cn).get('amountCents'), -123)
console.log(count + ' record formats tested')
assert.deepEqual(api.TransitAPDU.encode(api.SpEZLinkProtocol.purseHeader, [], 256), bytes('9032030000'))
assert.deepEqual(api.TransitAPDU.encode(api.TwICashProtocol.selectHeader, api.TwICashProtocol.selectPayload, 256),
  bytes('905A00000311871600'))
assert.equal(api.TransitAPDU.encode([0, 0, 0, 0], [], 257), null)
assert.equal(api.TransitAPDU.encode([0, 0, 0, 0], [256], 4), null)
const trip = new Uint8Array(48)
trip.set([255, 255, 255, 156], 21)
assert.equal(api.CnTunionProtocol.trip(trip).get('balanceCents'), -100)
