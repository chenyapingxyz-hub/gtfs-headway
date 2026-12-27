import {readFileSync, writeFileSync} from 'node:fs'
const read = path => readFileSync(new URL('../' + path, import.meta.url), 'utf8')
const template = read('examples/browser/index.html')
const code = read('_build/js/release/build/cmd/web/web.js')
if (template.split('<!--ENGINE-->').length !== 2 || /<\/script/i.test(code)) {
  throw Error('Unsafe or missing script slot')
}
const page = template.replace('<!--ENGINE-->', () => '<script>\n' + code + '\n</script>')
writeFileSync(new URL('../_build/headway.html', import.meta.url), page)
console.log('Open _build/headway.html directly in a browser.')
