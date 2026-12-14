import { wasm2conv, wasmBytesToInstance } from "./ulong2real.mjs";

/** @import { SyncReader, SyncWriter } from "./ulong2real.mjs" */

/** @type {Uint8Array} */
const wasmBytes = Deno.readFileSync("./ulong2real.wasm");

const imain = () =>
  Promise.resolve().then((_) => {
    /** @type {Promise<WebAssembly.Instance>} */
    const pins = wasmBytesToInstance(wasmBytes);

    return pins.then((ins) => {
      /** @type {function(SyncReader): function(SyncWriter): void} */
      const conv = wasm2conv(ins);

      conv(Deno.stdin)(Deno.stdout);
    });
  });

imain().catch(console.error);
