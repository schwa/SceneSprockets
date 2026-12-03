import CoreGraphics
import Metal
import MetalKit
import simd

// Generated planet surfaces for the keynote's Scene Graph slide (#692): equirectangular images from fractal noise
// sampled on the unit sphere, so they have no seam at the date line and no pinching at the poles.
enum PlanetTextures {
    enum Kind {
        case rocky, oceanic, banded, moon
    }

    // Made once: the noise is slow in debug builds, and every keynote builds this slide.
    @MainActor private static var cache: [Kind: MTLTexture] = [:]

    @MainActor
    static func texture(_ kind: Kind, device: MTLDevice) -> MTLTexture? {
        if let texture = cache[kind] {
            return texture
        }
        guard let image = image(kind), let texture = try? MTKTextureLoader(device: device).newTexture(cgImage: image, options: [.SRGB: true, .generateMipmaps: true]) else {
            return nil
        }
        cache[kind] = texture
        return texture
    }

    static func image(_ kind: Kind, width: Int = 128, height: Int = 64) -> CGImage? {
        var pixels = [UInt8](repeating: 255, count: width * height * 4)
        for y in 0..<height {
            let latitude = (0.5 - (Float(y) + 0.5) / Float(height)) * .pi
            for x in 0..<width {
                let longitude = ((Float(x) + 0.5) / Float(width)) * 2 * .pi
                let point = SIMD3<Float>(cos(latitude) * cos(longitude), sin(latitude), cos(latitude) * sin(longitude))
                let color = Self.color(kind, point: point, latitude: latitude)
                let index = (y * width + x) * 4
                pixels[index] = UInt8(min(max(color.x, 0), 1) * 255)
                pixels[index + 1] = UInt8(min(max(color.y, 0), 1) * 255)
                pixels[index + 2] = UInt8(min(max(color.z, 0), 1) * 255)
            }
        }
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else {
            return nil
        }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    // sRGB colors.
    private static func color(_ kind: Kind, point: SIMD3<Float>, latitude: Float) -> SIMD3<Float> {
        switch kind {
        case .rocky:
            let n = fractal(point * 4)
            let base = mix(SIMD3<Float>(0.55, 0.25, 0.15), [0.85, 0.5, 0.3], t: n)
            // Dark craters where fine noise dips.
            return fractal(point * 12 + 7) < 0.35 ? base * 0.7 : base
        case .oceanic:
            let land = fractal(point * 2.5)
            let ice = abs(latitude) > 1.2 - 0.15 * fractal(point * 6 + 3)
            if ice {
                return [0.92, 0.95, 1]
            }
            if land > 0.55 {
                return mix([0.25, 0.5, 0.2], [0.55, 0.45, 0.3], t: (land - 0.55) * 3)
            }
            return mix([0.05, 0.15, 0.45], [0.15, 0.35, 0.7], t: land / 0.55)
        case .banded:
            let band = sin(latitude * 14 + fractal(point * 3) * 3) * 0.5 + 0.5
            return mix([0.75, 0.62, 0.42], [0.95, 0.88, 0.7], t: band)
        case .moon:
            let n = fractal(point * 5)
            return SIMD3(repeating: 0.45 + 0.4 * n) * (fractal(point * 14 + 5) < 0.32 ? 0.75 : 1)
        }
    }

    private static func mix(_ a: SIMD3<Float>, _ b: SIMD3<Float>, t: Float) -> SIMD3<Float> {
        simd_mix(a, b, SIMD3(repeating: min(max(t, 0), 1)))
    }

    // Four octaves of value noise, about 0...1.
    private static func fractal(_ point: SIMD3<Float>) -> Float {
        var sum: Float = 0
        var amplitude: Float = 0.5
        var p = point
        for _ in 0..<4 {
            sum += amplitude * valueNoise(p)
            amplitude *= 0.5
            p *= 2.03
        }
        return sum / 0.9375
    }

    private static func valueNoise(_ point: SIMD3<Float>) -> Float {
        let cell = floor(point)
        let f = point - cell
        let u = f * f * (3 - 2 * f)
        func corner(_ dx: Float, _ dy: Float, _ dz: Float) -> Float {
            hash(cell + [dx, dy, dz])
        }
        let x00 = simd_mix(corner(0, 0, 0), corner(1, 0, 0), u.x)
        let x10 = simd_mix(corner(0, 1, 0), corner(1, 1, 0), u.x)
        let x01 = simd_mix(corner(0, 0, 1), corner(1, 0, 1), u.x)
        let x11 = simd_mix(corner(0, 1, 1), corner(1, 1, 1), u.x)
        return simd_mix(simd_mix(x00, x10, u.y), simd_mix(x01, x11, u.y), u.z)
    }

    private static func hash(_ point: SIMD3<Float>) -> Float {
        let value = sin(simd_dot(point, [127.1, 311.7, 74.7])) * 43_758.547
        return value - floor(value)
    }
}
