import { readFileSync } from 'node:fs'
import '../_build/js/release/build/cmd/web/web.js'

const [file, seconds = '0'] = process.argv.slice(2)
if (!file || !/^\d+$/.test(seconds) || Number(seconds) > 86400) {
  console.error('Usage: node tools/inspect.mjs frequencies.txt [stop-seconds 0..86400]')
  process.exitCode = 2
} else {
  try {
    const bytes = readFileSync(file)
    if (bytes.length > 1048576) throw Error('Input exceeds 1 MiB')
    const csv = new TextDecoder('utf-8', {fatal:true}).decode(bytes)
    const report = globalThis.auditGTFS(csv, Number(seconds))
    console.log(report)
    if (JSON.parse(report).error) process.exitCode = 1
  } catch (e) {
    console.error(e.message)
    process.exitCode = 2
  }
}
