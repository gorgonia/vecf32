//go:build arm64 && !noasm && !sse && !avx
// +build arm64,!noasm,!sse,!avx

package vecf32

// Add performs a̅ + b̅. a̅ will be clobbered
func Add(a, b []float32) {
	b = b[:len(a)]
	addAsm(a, b)
}

//go:noescape
func addAsm(a, b []float32)

// Sub performs a̅ - b̅. a̅ will be clobbered
func Sub(a, b []float32) {
	b = b[:len(a)]
	subAsm(a, b)
}

//go:noescape
func subAsm(a, b []float32)

// Mul performs a̅ × b̅. a̅ will be clobbered
func Mul(a, b []float32) {
	b = b[:len(a)]
	mulAsm(a, b)
}

//go:noescape
func mulAsm(a, b []float32)

// Div performs a̅ ÷ b̅. a̅ will be clobbered. The result of a division by zero is ±Inf, or NaN for 0 ÷ 0
func Div(a, b []float32) {
	b = b[:len(a)]
	divAsm(a, b)
}

//go:noescape
func divAsm(a, b []float32)

// Sqrt performs √a̅ elementwise. a̅ will be clobbered
func Sqrt(a []float32) { sqrtAsm(a) }

//go:noescape
func sqrtAsm(a []float32)

// InvSqrt performs 1/√a̅ elementwise. a̅ will be clobbered
func InvSqrt(a []float32) { invSqrtAsm(a) }

//go:noescape
func invSqrtAsm(a []float32)

// Sum sums a slice of float32 and returns a float32
func Sum(a []float32) float32 { return sum(a) }

//go:noescape
func sum(a []float32) (retVal float32)

//go:noescape
func scaleAsm(a []float32, s float32)

func scale(a []float32, s float32) { scaleAsm(a, s) }

//go:noescape
func incrScaleAsm(a []float32, s float32, incr []float32)

func incrScale(a []float32, s float32, incr []float32) { incrScaleAsm(a, s, incr) }
