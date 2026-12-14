#!/bin/sh

input() {
	dd \
		if=/dev/zero \
		bs=1048576 \
		count=16384 \
		status=none
}

input |
	deno \
		--allow-read \
		bench.mjs |
	dd of=/dev/null bs=1048576 status=progress
