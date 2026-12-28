//go:build arm64 && !noasm && !sse && !avx
// +build arm64,!noasm,!sse,!avx

#include "textflag.h"

// The assembler of older versions of Go doesn't know these instructions. They work on 4 floats, and the operands are in Go's order:
// the destination is the last one. FSUB is d = n - m, FDIV is d = n / m, and FMLA is d += n * m.
#define FADD(m, n, d) WORD $(0x4E20D400 | (m)<<16 | (n)<<5 | (d))
#define FSUB(m, n, d) WORD $(0x4EA0D400 | (m)<<16 | (n)<<5 | (d))
#define FMUL(m, n, d) WORD $(0x6E20DC00 | (m)<<16 | (n)<<5 | (d))
#define FDIV(m, n, d) WORD $(0x6E20FC00 | (m)<<16 | (n)<<5 | (d))
#define FMLA(m, n, d) WORD $(0x4E20CC00 | (m)<<16 | (n)<<5 | (d))
#define FADDP(m, n, d) WORD $(0x6E20D400 | (m)<<16 | (n)<<5 | (d))
#define FSQRT(n, d) WORD $(0x6EA1F800 | (n)<<5 | (d))

// func addAsm(a, b []float32)
TEXT ·addAsm(SB), NOSPLIT, $0-48
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	MOVD b_base+24(FP), R2
	SUBS $16, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.S4, V1.S4, V2.S4, V3.S4]
	VLD1.P 64(R2), [V4.S4, V5.S4, V6.S4, V7.S4]
	FADD(4, 0, 0)
	FADD(5, 1, 1)
	FADD(6, 2, 2)
	FADD(7, 3, 3)
	VST1.P [V0.S4, V1.S4, V2.S4, V3.S4], 64(R0)
	SUBS $16, R1
	BGE  blocks

tail:
	ADDS $12, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.S4]
	VLD1.P 16(R2), [V4.S4]
	FADD(4, 0, 0)
	VST1.P [V0.S4], 16(R0)
	SUBS $4, R1
	BGE  vectors

rest:
	ADDS $4, R1
	BEQ  done

elements:
	FMOVS (R0), F0
	FMOVS.P 4(R2), F4
	FADDS F4, F0, F0
	FMOVS.P F0, 4(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func subAsm(a, b []float32)
TEXT ·subAsm(SB), NOSPLIT, $0-48
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	MOVD b_base+24(FP), R2
	SUBS $16, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.S4, V1.S4, V2.S4, V3.S4]
	VLD1.P 64(R2), [V4.S4, V5.S4, V6.S4, V7.S4]
	FSUB(4, 0, 0)
	FSUB(5, 1, 1)
	FSUB(6, 2, 2)
	FSUB(7, 3, 3)
	VST1.P [V0.S4, V1.S4, V2.S4, V3.S4], 64(R0)
	SUBS $16, R1
	BGE  blocks

tail:
	ADDS $12, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.S4]
	VLD1.P 16(R2), [V4.S4]
	FSUB(4, 0, 0)
	VST1.P [V0.S4], 16(R0)
	SUBS $4, R1
	BGE  vectors

rest:
	ADDS $4, R1
	BEQ  done

elements:
	FMOVS (R0), F0
	FMOVS.P 4(R2), F4
	FSUBS F4, F0, F0
	FMOVS.P F0, 4(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func mulAsm(a, b []float32)
TEXT ·mulAsm(SB), NOSPLIT, $0-48
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	MOVD b_base+24(FP), R2
	SUBS $16, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.S4, V1.S4, V2.S4, V3.S4]
	VLD1.P 64(R2), [V4.S4, V5.S4, V6.S4, V7.S4]
	FMUL(4, 0, 0)
	FMUL(5, 1, 1)
	FMUL(6, 2, 2)
	FMUL(7, 3, 3)
	VST1.P [V0.S4, V1.S4, V2.S4, V3.S4], 64(R0)
	SUBS $16, R1
	BGE  blocks

tail:
	ADDS $12, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.S4]
	VLD1.P 16(R2), [V4.S4]
	FMUL(4, 0, 0)
	VST1.P [V0.S4], 16(R0)
	SUBS $4, R1
	BGE  vectors

rest:
	ADDS $4, R1
	BEQ  done

elements:
	FMOVS (R0), F0
	FMOVS.P 4(R2), F4
	FMULS F4, F0, F0
	FMOVS.P F0, 4(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func divAsm(a, b []float32)
TEXT ·divAsm(SB), NOSPLIT, $0-48
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	MOVD b_base+24(FP), R2
	SUBS $16, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.S4, V1.S4, V2.S4, V3.S4]
	VLD1.P 64(R2), [V4.S4, V5.S4, V6.S4, V7.S4]
	FDIV(4, 0, 0)
	FDIV(5, 1, 1)
	FDIV(6, 2, 2)
	FDIV(7, 3, 3)
	VST1.P [V0.S4, V1.S4, V2.S4, V3.S4], 64(R0)
	SUBS $16, R1
	BGE  blocks

tail:
	ADDS $12, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.S4]
	VLD1.P 16(R2), [V4.S4]
	FDIV(4, 0, 0)
	VST1.P [V0.S4], 16(R0)
	SUBS $4, R1
	BGE  vectors

rest:
	ADDS $4, R1
	BEQ  done

elements:
	FMOVS (R0), F0
	FMOVS.P 4(R2), F4
	FDIVS F4, F0, F0
	FMOVS.P F0, 4(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func sqrtAsm(a []float32)
TEXT ·sqrtAsm(SB), NOSPLIT, $0-24
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	SUBS $16, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.S4, V1.S4, V2.S4, V3.S4]
	FSQRT(0, 0)
	FSQRT(1, 1)
	FSQRT(2, 2)
	FSQRT(3, 3)
	VST1.P [V0.S4, V1.S4, V2.S4, V3.S4], 64(R0)
	SUBS $16, R1
	BGE  blocks

tail:
	ADDS $12, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.S4]
	FSQRT(0, 0)
	VST1.P [V0.S4], 16(R0)
	SUBS $4, R1
	BGE  vectors

rest:
	ADDS $4, R1
	BEQ  done

elements:
	FMOVS (R0), F0
	FSQRTS F0, F0
	FMOVS.P F0, 4(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func invSqrtAsm(a []float32)
TEXT ·invSqrtAsm(SB), NOSPLIT, $0-24
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	FMOVS $1.0, F20
	VDUP V20.S[0], V20.S4
	SUBS $16, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.S4, V1.S4, V2.S4, V3.S4]
	FSQRT(0, 0)
	FDIV(0, 20, 0)
	FSQRT(1, 1)
	FDIV(1, 20, 1)
	FSQRT(2, 2)
	FDIV(2, 20, 2)
	FSQRT(3, 3)
	FDIV(3, 20, 3)
	VST1.P [V0.S4, V1.S4, V2.S4, V3.S4], 64(R0)
	SUBS $16, R1
	BGE  blocks

tail:
	ADDS $12, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.S4]
	FSQRT(0, 0)
	FDIV(0, 20, 0)
	VST1.P [V0.S4], 16(R0)
	SUBS $4, R1
	BGE  vectors

rest:
	ADDS $4, R1
	BEQ  done

elements:
	FMOVS (R0), F0
	FSQRTS F0, F0
	FDIVS F0, F20, F0
	FMOVS.P F0, 4(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func scaleAsm(a []float32, s float32)
TEXT ·scaleAsm(SB), NOSPLIT, $0-28
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	FMOVS s+24(FP), F20
	VDUP V20.S[0], V20.S4
	SUBS $16, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.S4, V1.S4, V2.S4, V3.S4]
	FMUL(20, 0, 0)
	FMUL(20, 1, 1)
	FMUL(20, 2, 2)
	FMUL(20, 3, 3)
	VST1.P [V0.S4, V1.S4, V2.S4, V3.S4], 64(R0)
	SUBS $16, R1
	BGE  blocks

tail:
	ADDS $12, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.S4]
	FMUL(20, 0, 0)
	VST1.P [V0.S4], 16(R0)
	SUBS $4, R1
	BGE  vectors

rest:
	ADDS $4, R1
	BEQ  done

elements:
	FMOVS (R0), F0
	FMULS F20, F0, F0
	FMOVS.P F0, 4(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func incrScaleAsm(a []float32, s float32, incr []float32)
TEXT ·incrScaleAsm(SB), NOSPLIT, $0-56
	MOVD a_base+0(FP), R2
	MOVD a_len+8(FP), R1
	MOVD incr_base+32(FP), R0
	FMOVS s+24(FP), F20
	VDUP V20.S[0], V20.S4
	SUBS $16, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.S4, V1.S4, V2.S4, V3.S4]
	VLD1.P 64(R2), [V4.S4, V5.S4, V6.S4, V7.S4]
	FMLA(20, 4, 0)
	FMLA(20, 5, 1)
	FMLA(20, 6, 2)
	FMLA(20, 7, 3)
	VST1.P [V0.S4, V1.S4, V2.S4, V3.S4], 64(R0)
	SUBS $16, R1
	BGE  blocks

tail:
	ADDS $12, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.S4]
	VLD1.P 16(R2), [V4.S4]
	FMLA(20, 4, 0)
	VST1.P [V0.S4], 16(R0)
	SUBS $4, R1
	BGE  vectors

rest:
	ADDS $4, R1
	BEQ  done

elements:
	FMOVS (R0), F0
	FMOVS.P 4(R2), F4
	FMADDS F20, F0, F4, F0
	FMOVS.P F0, 4(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func sum(a []float32) (retVal float32)
TEXT ·sum(SB), NOSPLIT, $0-28
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	VEOR V16.B16, V16.B16, V16.B16
	VEOR V17.B16, V17.B16, V17.B16
	VEOR V18.B16, V18.B16, V18.B16
	VEOR V19.B16, V19.B16, V19.B16
	SUBS $16, R1
	BLT  tail

blocks:
	VLD1.P 64(R0), [V0.S4, V1.S4, V2.S4, V3.S4]
	FADD(0, 16, 16)
	FADD(1, 17, 17)
	FADD(2, 18, 18)
	FADD(3, 19, 19)
	SUBS $16, R1
	BGE  blocks

tail:
	ADDS $12, R1
	BLT  rest

vectors:
	VLD1.P 16(R0), [V0.S4]
	FADD(0, 16, 16)
	SUBS $4, R1
	BGE  vectors

rest:
	FADD(17, 16, 16)
	FADD(19, 18, 18)
	FADD(18, 16, 16)
	FADDP(16, 16, 16)
	FADDP(16, 16, 16)
	ADDS $4, R1
	BEQ  done

elements:
	FMOVS.P 4(R0), F0
	FADDS F0, F16, F16
	SUBS $1, R1
	BNE  elements

done:
	FMOVS F16, retVal+24(FP)
	RET
