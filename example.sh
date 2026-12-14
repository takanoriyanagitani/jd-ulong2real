#!/bin/bash

input() {
	dd \
		if=/dev/zero \
		bs=65472 \
		count=1 \
		status=none |
		cat \
			- \
			<(
				printf '0100 0000 0000 0000' | xxd -r -ps
				printf '0001 0000 0000 0000' | xxd -r -ps
				printf '0000 0100 0000 0000' | xxd -r -ps
				printf '0000 0001 0000 0000' | xxd -r -ps
				printf '0000 0000 0100 0000' | xxd -r -ps
				printf '0000 0000 0001 0000' | xxd -r -ps
				printf '0000 0000 0000 0100' | xxd -r -ps
				printf '0000 0000 0000 0001' | xxd -r -ps
			)
}

input |
	deno \
		--allow-read \
		bench.mjs |
	od -t f4
