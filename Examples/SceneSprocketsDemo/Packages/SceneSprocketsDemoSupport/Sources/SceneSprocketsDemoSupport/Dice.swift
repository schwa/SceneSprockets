import Foundation
import GeometryLite3D
import Metal
import MetalKit
import MetalSprocketsPBR
import MetalSprocketsPBRShaders
import SceneSprockets
import SceneSprocketsBlinnPhong
import SceneSprocketsPBR
import SceneSprocketsPhysics
import simd
import SwiftMesh

// The wooden tray and generated dice, shared by the keynote's Physics slide and the dice test scene. The dice are
// generated (DiceGeometry) and styled with PBR (DiceStyle); the tray texture is in Resources/Dice/README.md.
@MainActor
enum Dice {
    // The tray's inside, in world units.
    static let trayWidth: Float = 6
    static let trayDepth: Float = 4
    private static let wallHeight: Float = 0.6
    private static let wallThickness: Float = 0.2
    private static let dieSize: Float = 0.5
    // The OBJ is 8 units across.
    static let dieScale = dieSize / 8

    // A wooden floor and four walls, all static.
    static func buildTray(in root: SceneGraph.Node) {
        // Poly Haven's Dark Wood (CC0): color, normal, and roughness packed in green.
        let wood: any SceneMaterial = {
            let loader = MTKTextureLoader(device: demoDevice)
            func texture(_ name: String, sRGB: Bool) -> MTLTexture? {
                Bundle.module.url(forResource: name, withExtension: "jpg", subdirectory: "DemoAssets/Dice").flatMap {
                    try? loader.newTexture(URL: $0, options: [.SRGB: sRGB, .generateMipmaps: true, .origin: MTKTextureLoader.Origin.flippedVertically])
                }
            }
            guard let color = texture("DarkWood-Color", sRGB: true),
                  let normal = texture("DarkWood-Normal", sRGB: false),
                  let metallicRoughness = texture("DarkWood-MetallicRoughness", sRGB: false),
                  let placeholder = try? PBRMaterial.placeholderBinding(device: demoDevice)
            else {
                return BlinnPhongSceneMaterial.plastic([0.3, 0.1, 0.05], shininess: 24)
            }
            var bindings = Array(repeating: placeholder, count: Int(kPBRMaterialTextureCount.rawValue))
            let device = demoDevice
            func binding(_ texture: MTLTexture) -> PBRMaterial.Binding {
                // swiftlint:disable:next force_try
                try! .init(texture: texture, samplerDescriptor: placeholder.samplerDescriptor, device: device)
            }
            bindings[Int(kPBRTextureBaseColor.rawValue)] = binding(color)
            bindings[Int(kPBRTextureNormal.rawValue)] = binding(normal)
            bindings[Int(kPBRTextureMetallicRoughness.rawValue)] = binding(metallicRoughness)
            var uniforms = PBRMaterialUniforms.defaults(baseColor: [1, 1, 1, 1], metallic: 1, roughness: 1)
            uniforms.baseColor.enabled = 1
            uniforms.normal.enabled = 1
            uniforms.metallicRoughness.enabled = 1
            // A thin satin varnish.
            uniforms.clearcoatFactor = 0.3
            uniforms.clearcoatRoughnessFactor = 0.25
            return PBRSceneMaterial(PBRMaterial(name: "Dark Wood", uniforms: uniforms, textureBindings: bindings))
        }()
        let tray = root.addChild(SceneGraph.Node(label: "Tray"))
        let outerWidth = trayWidth + 2 * wallThickness
        let floor = tray.addChild(SceneGraph.Node(label: "Floor", shape: .box(width: outerWidth, height: 0.2, length: trayDepth + 2 * wallThickness), material: wood, transform: .init(translation: [0, -0.1, 0])))
        floor.physicsBody = .init(type: .static, shape: .boundingBox, friction: 0.6, restitution: 0.3)
        let walls: [(size: SIMD3<Float>, position: SIMD3<Float>)] = [
            ([outerWidth, wallHeight, wallThickness], [0, wallHeight / 2, -(trayDepth + wallThickness) / 2]),
            ([outerWidth, wallHeight, wallThickness], [0, wallHeight / 2, (trayDepth + wallThickness) / 2]),
            ([wallThickness, wallHeight, trayDepth], [-(trayWidth + wallThickness) / 2, wallHeight / 2, 0]),
            ([wallThickness, wallHeight, trayDepth], [(trayWidth + wallThickness) / 2, wallHeight / 2, 0])
        ]
        for wall in walls {
            let node = tray.addChild(SceneGraph.Node(label: "Wall", shape: .box(width: wall.size.x, height: wall.size.y, length: wall.size.z), material: wood, transform: .init(translation: wall.position)))
            node.physicsBody = .init(type: .static, shape: .boundingBox, friction: 0.4, restitution: 0.5)
        }
        // An invisible lid and invisible walls up to it, so a hard throw cannot leave the tray over the low walls.
        let lid = tray.addChild(SceneGraph.Node(label: "Lid", transform: .init(translation: [0, 3, 0])))
        lid.physicsBody = .init(type: .static, shape: .box(size: [outerWidth, 0.2, trayDepth]), friction: 0.2, restitution: 0.3)
        for wall in walls {
            let barrierHeight: Float = 3
            let barrier = tray.addChild(SceneGraph.Node(label: "Barrier", transform: .init(translation: [wall.position.x, barrierHeight / 2, wall.position.z])))
            barrier.physicsBody = .init(type: .static, shape: .box(size: [wall.size.x, barrierHeight, wall.size.z]), friction: 0.4, restitution: 0.5)
        }
    }

    // The dice in the assets, by number of faces.
    enum Kind: String, CaseIterable {
        case d4 = "D4", d6 = "D6", d8 = "D8", d10 = "D10", d12 = "D12", d20 = "D20"
    }

    // One die of `kind` in `style`, colliding as the convex hull of its mesh. Nil when the assets do not load.
    static func makeDie(_ kind: Kind, style: DiceStyle) -> SceneGraph.Node? {
        guard let parts = parts(for: kind) else {
            return nil
        }
        let key = "\(kind.rawValue) \(style.rawValue)"
        if materials[key] == nil {
            materials[key] = try? style.material(mask: parts.mask, normal: parts.normal)
        }
        guard let material = materials[key] else {
            return nil
        }
        let die = SceneGraph.Node(label: key, content: .mesh(parts.mesh, material: material))
        die.physicsBody = .init(type: .dynamic, shape: .convexHull, friction: 0.5, restitution: 0.35)
        return die
    }

    // Each kind's mesh, numbers mask and normal map, loaded on first use and shared between dice and styles.
    private struct Parts {
        var mesh: MetalMesh
        var mask: CGImage
        var normal: MTLTexture
    }

    private static var loadedParts: [Kind: Parts] = [:]
    private static var materials: [String: PBRSceneMaterial] = [:]

    private static func parts(for kind: Kind) -> Parts? {
        if let parts = loadedParts[kind] {
            return parts
        }
        let geometry = DiceGeometry(kind)
        guard let normal = try? MTKTextureLoader(device: demoDevice).newTexture(cgImage: geometry.normalMap, options: [.SRGB: false, .generateMipmaps: true]) else {
            return nil
        }
        let parts = Parts(mesh: MetalMesh(mesh: geometry.mesh, device: demoDevice, label: kind.rawValue), mask: geometry.mask, normal: normal)
        loadedParts[kind] = parts
        return parts
    }
}
