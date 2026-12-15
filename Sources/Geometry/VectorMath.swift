/// The few vector operations Geometry uses, on the standard library's SIMD types, in place of
/// Apple's `simd` (step 70), which exists only on Apple's systems: so Geometry builds for Linux
/// and WebAssembly too. The standard library has `pointwiseMin` and `pointwiseMax` already.
///
/// Each is written as Apple's own header writes it (`simd/geometry.h`, `simd/common.h`), so for
/// Doubles the results are the same to the last bit (checked on random vectors when written).
/// Floats differ in the last bit or two: Apple's normalize starts from the chip's quick
/// square-root estimate, and its cross product fuses multiplies and adds, neither of which every
/// platform has. Only meshes' normals and a few unit directions are Floats.
///
/// `@inlinable`, so a caller in another module gets them specialized for Float or Double, as
/// Apple's header functions are: unspecialized, the generic calls made SceneTests' label checks
/// take 70 s instead of a few (step 76c). The arithmetic is the same either way.

@inlinable public func dot<T: BinaryFloatingPoint & SIMDScalar>(_ a: SIMD2<T>, _ b: SIMD2<T>) -> T {
    a.x * b.x + a.y * b.y
}

@inlinable public func dot<T: BinaryFloatingPoint & SIMDScalar>(_ a: SIMD3<T>, _ b: SIMD3<T>) -> T {
    a.x * b.x + a.y * b.y + a.z * b.z
}

@inlinable public func cross<T: BinaryFloatingPoint & SIMDScalar>(_ a: SIMD3<T>, _ b: SIMD3<T>) -> SIMD3<T> {
    SIMD3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
}

@inlinable public func lengthSquared<T: BinaryFloatingPoint & SIMDScalar>(_ v: SIMD2<T>) -> T { dot(v, v) }
@inlinable public func lengthSquared<T: BinaryFloatingPoint & SIMDScalar>(_ v: SIMD3<T>) -> T { dot(v, v) }
@inlinable public func length<T: BinaryFloatingPoint & SIMDScalar>(_ v: SIMD2<T>) -> T { dot(v, v).squareRoot() }
@inlinable public func length<T: BinaryFloatingPoint & SIMDScalar>(_ v: SIMD3<T>) -> T { dot(v, v).squareRoot() }

/// `v` scaled to length 1, as `v` times the reciprocal of its length: a zero vector gives NaNs,
/// as `simd_normalize` does.
@inlinable public func normalize<T: BinaryFloatingPoint & SIMDScalar>(_ v: SIMD2<T>) -> SIMD2<T> { v * (1 / length(v)) }
@inlinable public func normalize<T: BinaryFloatingPoint & SIMDScalar>(_ v: SIMD3<T>) -> SIMD3<T> { v * (1 / length(v)) }
