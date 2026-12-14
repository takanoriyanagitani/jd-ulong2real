#!/bin/sh

set -u

deno test \
	--allow-read \
	--doc \
	ulong2real.mjs
