(module

	;; Page 0: unused
	;; Page 1: Input ulong(8192x u64)
	;; Page 2: Output float(8192x f32)
	(memory (export "memory") 3)

	;; loop: process 128B(8x v128)
	;; conv: 2x v128(4x u64) -> v128(4x f32)
	;; v0: u0, u1 = h0, l0, h1, l1
	;; v1: u2, u3 = h2, l2, h3, l3
	;; t0         = f0, f1, f2, f3
	;; t1         = f4, f5, f6, f7
	;; O0: o0, o1, o2, o3
	;; o0: f0*2^32 + f1 = fma(f0, 2^32, f1)
	;; o1: f2*2^32 + f3 = fma(f2, 2^32, f3)
	;; o2: f4*2^32 + f5 = fma(f4, 2^32, f5)
	;; o3: f6*2^32 + f7 = fma(f6, 2^32, f7)
	;;
	;; shuffle
	;; lo       hi       lo       hi
	;; 0 1 2 3  4 5 6 7  8 9 a b  c d e f
	;; g h i j  k l m n  o p q r  s t u v
	(func $ulong2real (export "ulong2real")
		(local $i i32)
		(local $rptr i32)
		(local $wptr i32)

		(local $pow32 v128)

		v128.const i32x4 0x4f80_0000 0x4f80_0000 0x4f80_0000 0x4f80_0000
		local.set $pow32

		i32.const 65536 local.set $i
		i32.const 0x0001_0000 local.set $rptr
		i32.const 0x0002_0000 local.set $wptr

		loop

			;; i0,i1 => o0(00~1f -> 00~0f)
			local.get $wptr
			local.get $rptr v128.load offset=0 local.get $rptr v128.load offset=16
			i8x16.shuffle 4 5 6 7  12 13 14 15  20 21 22 23  28 29 30 31
			f32x4.convert_i32x4_u
			local.get $pow32
			local.get $rptr v128.load offset=0 local.get $rptr v128.load offset=16
			i8x16.shuffle 0 1 2 3  8 9 10 11  16 17 18 19  24 25 26 27
			f32x4.convert_i32x4_u
			f32x4.relaxed_madd
			v128.store offset=0

			;; i2,i3 => o1(20~3f -> 10~1f)
			local.get $wptr
			local.get $rptr v128.load offset=32 local.get $rptr v128.load offset=48
			i8x16.shuffle 4 5 6 7  12 13 14 15  20 21 22 23  28 29 30 31
			f32x4.convert_i32x4_u
			local.get $pow32
			local.get $rptr v128.load offset=32 local.get $rptr v128.load offset=48
			i8x16.shuffle 0 1 2 3  8 9 10 11  16 17 18 19  24 25 26 27
			f32x4.convert_i32x4_u
			f32x4.relaxed_madd
			v128.store offset=16

			;; i4,i5 => o2(40~5f -> 20~2f)
			local.get $wptr
			local.get $rptr v128.load offset=64 local.get $rptr v128.load offset=80
			i8x16.shuffle 4 5 6 7  12 13 14 15  20 21 22 23  28 29 30 31
			f32x4.convert_i32x4_u
			local.get $pow32
			local.get $rptr v128.load offset=64 local.get $rptr v128.load offset=80
			i8x16.shuffle 0 1 2 3  8 9 10 11  16 17 18 19  24 25 26 27
			f32x4.convert_i32x4_u
			f32x4.relaxed_madd
			v128.store offset=32

			;; i6,i7 => o3(60~7f -> 30~3f)
			local.get $wptr
			local.get $rptr v128.load offset=96 local.get $rptr v128.load offset=112
			i8x16.shuffle 4 5 6 7  12 13 14 15  20 21 22 23  28 29 30 31
			f32x4.convert_i32x4_u
			local.get $pow32
			local.get $rptr v128.load offset=96 local.get $rptr v128.load offset=112
			i8x16.shuffle 0 1 2 3  8 9 10 11  16 17 18 19  24 25 26 27
			f32x4.convert_i32x4_u
			f32x4.relaxed_madd
			v128.store offset=48

			local.get $rptr i32.const 128 i32.add local.set $rptr
			local.get $wptr i32.const  64 i32.add local.set $wptr
			local.get $i i32.const 128 i32.sub local.tee $i br_if 0
		end
	)
)
