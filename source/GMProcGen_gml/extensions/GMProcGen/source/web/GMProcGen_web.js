// GMProcGen for HTML5: runs the extension's C++ (the same code as on every other platform, compiled to WebAssembly).
//
// GameMaker calls window.__EXT_NATIVE__<function> with the arguments extgen's GML prepares: numbers, strings, or
// (ArrayBuffer, length) pairs in extgen's wire format; buffer arguments arrive before that through
// __EXT_NATIVE__GMProcGen_queue_buffer, in order. WebAssembly cannot see those ArrayBuffers, so each call copies them
// in, runs the C++ wrapper, and copies back the buffers it may have written.
//
// @WASM@ and @FUNCTIONS@ are filled in by tools/web/make_js.mjs.
(function () {
    'use strict';
    var G = (typeof window !== 'undefined') ? window : (typeof globalThis !== 'undefined' ? globalThis : self);

    // name: [returns a string, parameters (n number, s string, a arguments, r result), which queued buffers are written]
    var FUNCTIONS = /*@FUNCTIONS@*/{};
    var WASM = '/*@WASM@*/';

    var wasm = null, problem = '', heap = null;
    var queue = [];
    var encoder = new TextEncoder(), decoder = new TextDecoder('utf-8');

    function memory() {                     // growing the memory replaces its ArrayBuffer
        if (!heap || heap.buffer !== wasm.memory.buffer) heap = new Uint8Array(wasm.memory.buffer);
        return heap;
    }

    function bytes() {
        var s = atob(WASM), n = s.length, b = new Uint8Array(n);
        for (var i = 0; i < n; i++) b[i] = s.charCodeAt(i);
        return b;
    }

    var none = function () { return 0; };
    var imports = {
        env: { emscripten_notify_memory_growth: none },
        wasi_snapshot_preview1: { fd_write: none, fd_close: none, fd_seek: none, proc_exit: none }
    };

    function start(instance) {
        if (wasm) return;
        wasm = instance.exports;
        if (wasm._initialize) wasm._initialize();
        WASM = '';
    }

    // Ready before the game starts. Browsers that refuse to compile on the main thread (old Chrome versions) get it
    // a moment later, usually still before the first step.
    try {
        start(new WebAssembly.Instance(new WebAssembly.Module(bytes()), imports));
    } catch (e) {
        problem = String(e);
        if (typeof WebAssembly !== 'undefined') {
            WebAssembly.instantiate(bytes(), imports).then(function (r) { start(r.instance); problem = ''; }, function (e2) {
                problem = String(e2);
                console.error('GMProcGen: WebAssembly could not start: ' + problem);
            });
        }
    }

    function view(address, size) {
        if (address instanceof ArrayBuffer) return new Uint8Array(address, 0, Math.min(size, address.byteLength));
        if (address && ArrayBuffer.isView(address)) return new Uint8Array(address.buffer, address.byteOffset, Math.min(size, address.byteLength));
        if (address && address.buffer instanceof ArrayBuffer) return new Uint8Array(address.buffer, 0, Math.min(size, address.buffer.byteLength));
        return null;
    }

    function alloc(size, taken) {
        var p = wasm.malloc(Math.max(8, size)) >>> 0;
        if (!p) throw new Error('GMProcGen: out of memory (' + size + ' bytes)');
        taken.push(p);
        return p;
    }

    function text(p) {
        var h = memory(), e = p >>> 0;
        while (h[e]) e++;
        return decoder.decode(h.subarray(p >>> 0, e));
    }

    function call(name, spec, args) {
        var buffers = queue, taken = [], back = [], out = [], i, j, v, p;
        queue = [];
        if (!wasm) {
            console.error('GMProcGen: ' + name + ' was called before WebAssembly was ready. ' + problem);
            return spec[0] ? '' : -10;
        }
        try {
            for (i = 0; i < buffers.length; i++) {
                v = view(buffers[i].address, buffers[i].size);
                // the same GameMaker buffer twice (input and output of one call): the same memory here too
                p = 0;
                for (j = 0; j < i && v; j++) if (buffers[j].view && buffers[j].view.buffer === v.buffer) { p = buffers[j].p; break; }
                buffers[i].view = v;
                if (v && !p) {
                    p = alloc(v.length, taken);
                    memory().set(v, p);
                }
                buffers[i].p = p;
                if (v && spec[2] & (1 << i)) back.push(buffers[i]);
                wasm.__EXT_NATIVE__GMProcGen_queue_buffer(p, v ? v.length : 0);
            }
            for (i = 0; i < spec[1].length; i++) {
                switch (spec[1][i]) {
                    case 'n': out.push(Number(args[i])); break;
                    case 's':
                        v = encoder.encode(String(args[i]));
                        p = alloc(v.length + 1, taken);
                        memory().set(v, p);
                        memory()[p + v.length] = 0;
                        out.push(p);
                        break;
                    case 'a':
                    case 'r':
                        v = view(args[i], Number(args[i + 1]));
                        p = alloc(v.length, taken);
                        if (spec[1][i] === 'a') memory().set(v, p);
                        else {
                            memory().fill(0, p, p + v.length);
                            back.push({ view: v, p: p });
                        }
                        out.push(p);
                        break;
                }
            }
            var r = wasm['__EXT_NATIVE__' + name].apply(null, out);
            for (i = 0; i < back.length; i++) back[i].view.set(memory().subarray(back[i].p, back[i].p + back[i].view.length));
            return spec[0] ? text(r) : r;
        } finally {
            for (i = 0; i < taken.length; i++) wasm.free(taken[i]);
        }
    }

    G.__EXT_NATIVE__GMProcGen_queue_buffer = function (address, size) {
        queue.push({ address: address, size: Number(size) });
        return 1;
    };
    Object.keys(FUNCTIONS).forEach(function (name) {
        var spec = FUNCTIONS[name];
        G['__EXT_NATIVE__' + name] = function () { return call(name, spec, arguments); };
    });
    G.GMProcGen_state = {
        isReady: function () { return !!wasm; },
        problem: function () { return problem; },
        memory: function () { return wasm ? wasm.memory.buffer.byteLength : 0; }
    };
})();
