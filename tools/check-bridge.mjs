import { readFileSync } from 'node:fs'
import { strict as assert } from 'node:assert'
import '../_build/js/release/build/cmd/web/web.js'

const check = (...args) => JSON.parse(globalThis.auditGTFS(...args))
const fixture = readFileSync(new URL('../fixtures/frequencies.txt', import.meta.url), 'utf8')
const {rows} = check(fixture)
assert.deepEqual(rows.map(row => row.line), [3,4,2])
assert.deepEqual(rows[0].times, [])
assert.equal(rows[1].exact, false)
assert.deepEqual(rows[2].times, ['23:50:00','24:00:00','24:10:00','24:20:00'])
assert.equal(check(fixture, 600).rows[2].times[0], '24:00:00')
for (const bad of [0.5, null, 86401, -1, 2**32, '7', NaN]) assert.ok(check(fixture, bad).error)
assert.ok(check(null).error)
assert.match(check(fixture.replace('A2,09:00', 'A2,08:58')).error, /lines 3, 4/)
const header = fixture.split('\n')[0]+'\n'
const tricky = '夜班 <A>&"🚌'
assert.equal(check(header + '"夜班 <A>&""🚌",0:00:00,24:00:01,2,1').rows[0].trip, tricky)
const dense = check(header + 'D,00:00:00,99:59:59,2,1').rows[0]
assert.equal(dense.times.length, 12)
assert.equal(dense.count, 180000)
assert.equal(dense.truncated, true)
const data = Array.from({length:5001}, (_,i)=>i+',00:00:00,01:00:00,120,0').join('\n')
assert.match(check(header + data).error, /5000/)
assert.match(check('x'.repeat(1048577)).error, /1048576/)
console.log('JS bridge passed, including Unicode, limits and overnight departures.')
