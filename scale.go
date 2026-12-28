//go:build !arm64 || noasm || sse || avx
// +build !arm64 noasm sse avx

package vecf32

func scale(a []float32, s float32) {
	for i, v := range a {
		a[i] = v * s
	}
}

func incrScale(a []float32, s float32, incr []float32) {
	incr = incr[:len(a)]
	for i, v := range a {
		incr[i] += v * s
	}
}
