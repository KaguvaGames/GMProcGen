// Makes extensions/GMProcGen/GMProcGen.js from source/web/GMProcGen_web.js, the compiled GMProcGen.wasm, and the list
// of functions in extgen's generated headers (so the web version always has exactly the functions of the others).
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import { fileURLToPath } from 'node:url';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const ext = path.join(root, 'source/GMProcGen_gml/extensions/GMProcGen');
const read = (f) => fs.readFileSync(path.join(ext, f), 'utf8');

// which buffer arguments a function writes: the ones called "out", and the points of procgen_points_relax
const written = {};
for (const m of read('source/code_gen/native/GMProcGenInternal_native.h').matchAll(/(procgen_\w+)\(([^;]*)\);/g)) {
    const names = [...m[2].matchAll(/GMBuffer (\w+)/g)].map((b) => b[1]);
    written[m[1]] = names.reduce((bits, n, i) => bits | (n === 'out' || m[1] === 'procgen_points_relax' ? 1 << i : 0), 0);
}

const table = {};
for (const m of read('source/code_gen/native/GMProcGenInternal_exports.h').matchAll(/GMEXPORT (double|char\*) __EXT_NATIVE__(\w+)\((.*)\);/g)) {
    const [, ret, name, args] = m;
    if (name === 'GMProcGen_queue_buffer') continue;
    const kinds = args ? args.split(', ').map((a) => a === 'char* __arg_buffer' ? 'a' : a === 'char* __ret_buffer' ? 'r' : a.startsWith('char*') ? 's' : 'n').join('') : '';
    table[name] = [ret === 'char*' ? 1 : 0, kinds, written[name] ?? 0];
}

const wasm = fs.readFileSync(path.join(ext, 'source/out/web/GMProcGen.wasm'));
const exported = new Set(WebAssembly.Module.exports(new WebAssembly.Module(wasm)).map((e) => e.name));
for (const n of Object.keys(table)) if (!exported.has('__EXT_NATIVE__' + n)) throw new Error(n + ' is missing in GMProcGen.wasm: rebuild it');

const js = '/* GMProcGen for HTML5. Made by tools/web/build_js.sh: edit source/web/GMProcGen_web.js or the C++, not this file.\n' +
    ' * Contains FastNoiseLite (MIT), Clipper2 (BSL-1.0) and earcut (ISC): see source/third_party/README.txt. */\n' +
    read('source/web/GMProcGen_web.js')
        .replace('/*@FUNCTIONS@*/{}', JSON.stringify(table))
        .replace('/*@WASM@*/', wasm.toString('base64'));
fs.writeFileSync(path.join(ext, 'GMProcGen.js'), js);
console.log(`GMProcGen.js: ${Object.keys(table).length} functions, ${js.length} bytes, ${zlib.gzipSync(js, { level: 9 }).length} gzipped`);
