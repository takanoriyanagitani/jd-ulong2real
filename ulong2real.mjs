/** @typedef {Uint8Array} Bytes */

/**
 * @typedef {object} SyncReader
 * @property {function(Bytes): number?} readSync
 */

/**
 * @typedef {object} SyncWriter
 * @property {function(Bytes): number} writeSync
 */

/** @type {function(SyncReader): function(Bytes): number} */
export const readFullSync = (srdr) => (bytes) => {
  /** @type {number} */
  let n = 0;

  while (true) {
    /** @type {boolean} */
    const nonFull = n < bytes.length;

    /** @type {boolean} */
    const full = !nonFull;
    if (full) return n;

    /** @type {number?} */
    const onum = srdr.readSync(bytes.subarray(n));
    if (null === onum) return n;

    /** @type {number} */
    const num = onum;

    n += num;
  }
};

/** @type {function(SyncWriter): function(Bytes): void} */
export const writeFullSync = (swtr) => (bytes) => {
  /** @type {number} */
  let n = 0;

  while (true) {
    /** @type {boolean} */
    const nonFull = n < bytes.length;

    /** @type {boolean} */
    const full = !nonFull;

    if (full) return;

    /** @type {number} */
    const wcnt = swtr.writeSync(bytes.subarray(n));
    n += wcnt;
  }
};

/**
 * @typedef {object} WasmResultObject
 * @property {WebAssembly.Instance} instance
 */

/** @type {function(Uint8Array): Promise<WebAssembly.Instance>} */
export const wasm2instance = (wasmBytes) => {
  return Promise.resolve().then((_) => {
    return WebAssembly.instantiate(wasmBytes)
      .then((ins) => {
        /** @type {unknown} */
        const unk = ins;
        const robj = /** @type {WasmResultObject} */ (unk);
        const { instance } = robj;
        return instance;
      });
  });
};

/**
 * @param {Uint8Array} wasmBytes
 * @returns {Promise<WebAssembly.Instance>}
 *
 * @example
 * ```js
 * import { ok } from "node:assert/strict";
 * import { wasmBytesToInstance } from "./ulong2real.mjs";
 *
 * Deno.test("empty wasm", async () => {
 *   const ins = await wasmBytesToInstance(
 *     new Uint8Array([0, 0x61, 0x73, 0x6d, 1, 0,0,0]),
 *   );
 *   ok(!! ins);
 * });
 * ```
 */
export const wasmBytesToInstance = (wasmBytes) => wasm2instance(wasmBytes);

/**
 * @typedef {function(SyncReader): function(SyncWriter): void} Conv
 */

/**
 * @typedef {object} ConvExports
 * @property {WebAssembly.Memory} memory
 * @property {function(): void} ulong2real
 */

/** @type {function(WebAssembly.Instance): Conv} */
export const wasm2conv = (instance) => (srdr) => (swtr) => {
  const exports = /** @type {ConvExports} */ (instance.exports);

  /** @type {Bytes} */
  const iview = new Uint8Array(exports.memory.buffer, 0x0001_0000, 65536);

  /** @type {Bytes} */
  const oview = new Uint8Array(exports.memory.buffer, 0x0002_0000, 32768);

  const conv = exports.ulong2real;

  while (true) {
    const n = readFullSync(srdr)(iview);
    if (0 === n) return;

    if (n != 65536) {
      console.warn(`partial read: ${n}`);
      return;
    }

    conv();

    writeFullSync(swtr)(oview);
  }
};
