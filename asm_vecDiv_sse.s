// +build sse
// +build amd64

#include "textflag.h"

// func divAsm(a, b []float32)
TEXT ·divAsm(SB), NOSPLIT, $0
	MOVQ a_data+0(FP), SI
	MOVQ b_data+24(FP), DI // use destination index register for this

	MOVQ a_len+8(FP), AX  // len(a) into AX

	// check if there are at least 16 elements
	SUBQ $16, AX
	JL   remainder

loop:

	// a[0]
	MOVUPS (SI), X0
	MOVUPS (DI), X1
	DIVPS  X1, X0
	MOVUPS X0, (SI)

	MOVUPS 16(SI), X2
	MOVUPS 16(DI), X3
	DIVPS  X3, X2
	MOVUPS X2, 16(SI)

	MOVUPS 32(SI), X4
	MOVUPS 32(DI), X5
	DIVPS  X5, X4
	MOVUPS X4, 32(SI)

	MOVUPS 48(SI), X6
	MOVUPS 48(DI), X7
	DIVPS  X7, X6
	MOVUPS X6, 48(SI)

	// update pointers. 4 registers, 4 elements each, 4 bytes per element
	ADDQ $64, SI
	ADDQ $64, DI

	// len(a) is now 4*4 elements less
	SUBQ $16, AX
	JGE  loop

remainder:
	ADDQ $16, AX
	JE   done

remainderloop:

	// copy into the appropriate registers
	MOVSS (SI), X0
	MOVSS (DI), X1
	DIVSS X1, X0

	// save it back
	MOVSS X0, (SI)

	// update pointer to the top of the data
	ADDQ $4, SI
	ADDQ $4, DI

	DECQ AX
	JNE  remainderloop

done:
	RET
