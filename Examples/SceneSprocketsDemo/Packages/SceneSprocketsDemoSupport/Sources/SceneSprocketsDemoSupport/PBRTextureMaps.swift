import CoreGraphics
import Foundation
import Metal
import MetalKit
import MetalSprocketsPBR
import MetalSprocketsPBRShaders
import SceneSprockets
import SceneSprocketsPBR

// The keynote's PBR Texture Maps slide (#694): one material built up a map at a time, from the dark wood textures
// (Poly Haven, CC0) and a generated emissive map.
@MainActor
enum PBRTextureMaps {
    enum Map: CaseIterable {
        case baseColor, normal, metallicRoughness, emissive

        var title: String {
            switch self {
            case .baseColor: "Color"
            case .normal: "+ Normal"
            case .metallicRoughness: "+ Roughness"
            case .emissive: "+ Emissive"
            }
        }
    }

    // A material with every map up to and including `last`. Nil when the textures do not load.
    static func material(upTo last: Map, device: MTLDevice) -> PBRSceneMaterial? {
        guard let textures = textures(device: device), let placeholder = try? PBRMaterial.placeholderBinding(device: device) else {
            return nil
        }
        func binding(_ texture: MTLTexture) -> PBRMaterial.Binding? {
            try? .init(texture: texture, samplerDescriptor: placeholder.samplerDescriptor, device: device)
        }
        let maps = Map.allCases.prefix { $0 != last } + [last]
        var bindings = Array(repeating: placeholder, count: Int(kPBRMaterialTextureCount.rawValue))
        var uniforms = PBRMaterialUniforms.defaults(baseColor: [1, 1, 1, 1], metallic: 0, roughness: 0.55)
        for map in maps {
            switch map {
            case .baseColor:
                bindings[Int(kPBRTextureBaseColor.rawValue)] = binding(textures.color) ?? placeholder
                uniforms.baseColor.enabled = 1
            case .normal:
                bindings[Int(kPBRTextureNormal.rawValue)] = binding(textures.normal) ?? placeholder
                uniforms.normal.enabled = 1
            case .metallicRoughness:
                bindings[Int(kPBRTextureMetallicRoughness.rawValue)] = binding(textures.metallicRoughness) ?? placeholder
                uniforms.metallicRoughness.enabled = 1
                uniforms.metallicFactor = 1
                uniforms.roughnessFactor = 1
            case .emissive:
                bindings[Int(kPBRTextureEmissive.rawValue)] = binding(textures.emissive) ?? placeholder
                uniforms.emissive.enabled = 1
                uniforms.emissiveFactor = [1, 0.55, 0.2]
                uniforms.emissiveStrength = 3
            }
        }
        return PBRSceneMaterial(PBRMaterial(name: last.title, uniforms: uniforms, textureBindings: bindings))
    }

    private struct Textures {
        var color: MTLTexture
        var normal: MTLTexture
        var metallicRoughness: MTLTexture
        var emissive: MTLTexture
    }

    private static var loaded: Textures?

    private static func textures(device: MTLDevice) -> Textures? {
        if let loaded {
            return loaded
        }
        let loader = MTKTextureLoader(device: device)
        func load(_ name: String, sRGB: Bool) -> MTLTexture? {
            Bundle.module.url(forResource: name, withExtension: "jpg", subdirectory: "DemoAssets/Dice").flatMap {
                try? loader.newTexture(URL: $0, options: [.SRGB: sRGB, .generateMipmaps: true, .origin: MTKTextureLoader.Origin.flippedVertically])
            }
        }
        guard let color = load("DarkWood-Color", sRGB: true),
              let normal = load("DarkWood-Normal", sRGB: false),
              let metallicRoughness = load("DarkWood-MetallicRoughness", sRGB: false),
              let emissiveImage = emissiveImage(),
              let emissive = try? loader.newTexture(cgImage: emissiveImage, options: [.SRGB: true, .generateMipmaps: true])
        else {
            return nil
        }
        let textures = Textures(color: color, normal: normal, metallicRoughness: metallicRoughness, emissive: emissive)
        loaded = textures
        return textures
    }

    // Thin glowing lines across black, like embers in the wood's grain.
    private static func emissiveImage(size: Int = 256) -> CGImage? {
        guard let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
            return nil
        }
        context.setFillColor(gray: 0, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: size, height: size))
        context.setStrokeColor(gray: 1, alpha: 1)
        context.setLineWidth(3)
        let s = CGFloat(size)
        for index in 0..<5 {
            let y = s * (CGFloat(index) + 0.5) / 5
            context.move(to: CGPoint(x: 0, y: y))
            context.addCurve(to: CGPoint(x: s, y: y + 10), control1: CGPoint(x: s * 0.33, y: y - 18), control2: CGPoint(x: s * 0.66, y: y + 22))
        }
        context.strokePath()
        return context.makeImage()
    }
}
