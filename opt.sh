#!/bin/sh

iwasm=./ulong2real.wasm

wasm-opt \
	-O4 \
	-o opt.wasm \
	--enable-simd \
	--enable-relaxed-simd \
	--enable-bulk-memory \
	--enable-nontrapping-float-to-int \
	--enable-multivalue \
	--enable-tail-call \
	--enable-mutable-globals \
	--enable-extended-const \
	--enable-fp16 \
	--monomorphize \
	--precompute \
	--precompute-propagate \
	--reorder-functions \
	--low-memory-unused \
	--fast-math \
	--zero-filled-memory \
	"${iwasm}"
