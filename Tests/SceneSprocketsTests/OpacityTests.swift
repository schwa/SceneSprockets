import CoreGraphics
import GeometryLite3D
import Metal
import MetalSprockets
import MetalSprocketsPBR
@testable import SceneSprockets
@testable import SceneSprocketsBlinnPhong
@testable import SceneSprocketsPBR
@testable import SceneSprocketsShaderMaterial
import simd
import SwiftMesh
import Testing

// #76

@Test
func opacityIsInheritedByMeshEntries() throws {
    let quad = SceneGraph.Shape.plane(width: 1, height: 1).metalMesh()
    let material = BlinnPhongSceneMaterial(ambient: .color(1), diffuse: .color(0), specular: .color(0), shininess: 1)
    let root = SceneGraph.Node()
    let parent = root.addChild(SceneGraph.Node())
    let child = parent.addChild(SceneGraph.Node(content: .mesh(quad, material: material)))
    let graph = SceneGraph(root: root)
    #expect(graph.meshEntries().first?.opacity == 1)
    #expect(graph.meshEntries().first?.isTransparent == false)
    parent.opacity = 0.5
    child.opacity = 0.5
    let entry = try #require(graph.meshEntries().first)
    #expect(abs(entry.opacity - 0.25) < 1e-6)
    #expect(entry.isTransparent)
}

@Test
func fadeActionsChangeOpacity() {
    let node = SceneGraph.Node()
    let graph = SceneGraph(root: node)
    node.run(.fadeOut(duration: 2))
    graph.advanceActions(by: 1)
    #expect(abs(node.opacity - 0.5) < 1e-4)
    graph.advanceActions(by: 5)
    #expect(node.opacity == 0)
    node.run(.fadeIn(duration: 1))
    graph.advanceActions(by: 1)
    #expect(node.opacity == 1)
    node.run(.fadeOpacity(to: 0.2, duration: 1))
    graph.advanceActions(by: 1)
    #expect(abs(node.opacity - 0.2) < 1e-4)
    node.run(.fadeOpacity(by: 0.3, duration: 1))
    graph.advanceActions(by: 1)
    #expect(abs(node.opacity - 0.5) < 1e-4)
}

// #108: a PBR red quad at node opacity 0.5 in front of an emissive blue Blinn-Phong quad. Returns the center pixel
// (BGRA) and the renderer, so tests can check model reuse.
@MainActor
private func pbrOverBlue(opacity: Float, renderer pbrRenderer: PBRMaterialRenderer? = nil, fader: SceneGraph.Node? = nil) throws -> (pixel: SIMD4<UInt8>, renderer: PBRMaterialRenderer, fader: SceneGraph.Node, graph: SceneGraph) {
    let quad = SceneGraph.Shape.plane(width: 2, height: 2).metalMesh()
    let root = SceneGraph.Node()
    root.addChild(SceneGraph.Node(transform: .init(translation: [0, 0, 3]), content: .camera(Camera(projection: PerspectiveProjection(verticalAngleOfView: .degrees(40))))))
    let red = PBRSceneMaterial(baseColor: [1, 0, 0])
    let fader = fader ?? SceneGraph.Node(transform: .init(translation: [0, 0, 0.5]), content: .mesh(quad, material: red))
    root.addChild(fader)
    fader.opacity = opacity
    root.addChild(SceneGraph.Node(content: .mesh(quad, material: BlinnPhongSceneMaterial(ambient: .color(0), diffuse: .color(0), specular: .color(0), shininess: 1, emission: .color([0, 0, 1])))))
    let pbrRenderer = pbrRenderer ?? PBRMaterialRenderer()
    let graph = SceneGraph(root: root)
    let texture = try OffscreenRenderer(size: CGSize(width: 16, height: 16)).render(SceneGraphElement(sceneGraph: graph, aspectRatio: 1, renderers: [BlinnPhongMaterialRenderer(ambientLightColor: .zero), pbrRenderer])).texture
    var value = SIMD4<UInt8>.zero
    texture.getBytes(&value, bytesPerRow: 4, from: MTLRegionMake2D(8, 8, 1, 1), mipmapLevel: 0)
    return (value, pbrRenderer, fader, graph)
}

@Test(.enabled(if: deviceSupportsMetal4))
@MainActor
func pbrNodeOpacityBlends() throws {
    // Opaque, the lit red quad hides the blue one (its blue channel is only environment light). At half opacity,
    // blue shows through and red drops.
    let opaque = try pbrOverBlue(opacity: 1).pixel
    let half = try pbrOverBlue(opacity: 0.5).pixel
    #expect(Int(half.x) > Int(opaque.x) + 40)
    #expect(Int(half.z) < Int(opaque.z) - 40)
}

@Test(.enabled(if: deviceSupportsMetal4))
@MainActor
func pbrOpacityChangeReusesTheModel() throws {
    let first = try pbrOverBlue(opacity: 0.5)
    let entries = first.graph.meshEntries().filter { $0.material is PBRSceneMaterial }
    let model = try first.renderer.model(for: entries, structureRevision: first.graph.revision.structure)
    first.fader.opacity = 0.3
    let changed = first.graph.meshEntries().filter { $0.material is PBRSceneMaterial }
    #expect(try first.renderer.model(for: changed, structureRevision: first.graph.revision.structure) === model)
}

// #327: a faded closed Blinn-Phong box blends as one surface, like a faded quad, not back faces then front faces.
@Test(.enabled(if: deviceSupportsMetal4))
@MainActor
func fadedClosedMeshBlendsOnce() throws {
    func red(_ mesh: MetalMesh) throws -> UInt8 {
        let root = SceneGraph.Node()
        root.addChild(SceneGraph.Node(transform: .init(translation: [0, 0, 4]), content: .camera(Camera(projection: PerspectiveProjection(verticalAngleOfView: .degrees(40))))))
        let material = BlinnPhongSceneMaterial(ambient: .color(0), diffuse: .color(0), specular: .color(0), shininess: 1, emission: .color([1, 0, 0]))
        root.addChild(SceneGraph.Node(content: .mesh(mesh, material: material))).opacity = 0.5
        let element = SceneGraphElement(sceneGraph: SceneGraph(root: root), aspectRatio: 1, renderers: [BlinnPhongMaterialRenderer(ambientLightColor: .zero)])
        let texture = try OffscreenRenderer(size: CGSize(width: 16, height: 16)).render(element).texture
        var value = SIMD4<UInt8>.zero
        texture.getBytes(&value, bytesPerRow: 4, from: MTLRegionMake2D(8, 8, 1, 1), mipmapLevel: 0)
        return value.z
    }
    let box = try red(SceneGraph.Shape.box(width: 1, height: 1, length: 1).metalMesh())
    let quad = try red(SceneGraph.Shape.plane(width: 1, height: 1).metalMesh())
    #expect(abs(Int(box) - Int(quad)) < 6)
}

// #690: a faded closed ShaderMaterial box blends as one surface too, like a faded quad.
@Test(.enabled(if: deviceSupportsMetal4))
@MainActor
func fadedClosedShaderMaterialMeshBlendsOnce() throws {
    func red(_ mesh: MetalMesh) throws -> UInt8 {
        let root = SceneGraph.Node()
        root.addChild(SceneGraph.Node(transform: .init(translation: [0, 0, 4]), content: .camera(Camera(projection: PerspectiveProjection(verticalAngleOfView: .degrees(40))))))
        root.addChild(SceneGraph.Node(content: .mesh(mesh, material: ShaderMaterial.rim(color: [1, 0, 0])))).opacity = 0.5
        let element = SceneGraphElement(sceneGraph: SceneGraph(root: root), aspectRatio: 1, renderers: [ShaderMaterialRenderer()])
        let texture = try OffscreenRenderer(size: CGSize(width: 16, height: 16)).render(element).texture
        var value = SIMD4<UInt8>.zero
        texture.getBytes(&value, bytesPerRow: 4, from: MTLRegionMake2D(8, 8, 1, 1), mipmapLevel: 0)
        return value.z
    }
    let box = try red(SceneGraph.Shape.box(width: 1, height: 1, length: 1).metalMesh())
    let quad = try red(SceneGraph.Shape.plane(width: 1, height: 1).metalMesh())
    #expect(abs(Int(box) - Int(quad)) < 6, "box \(box), quad \(quad)")
}

// A half-opaque red quad (opacity from its parent node) in front of an opaque blue quad: both colors show.
@Test(.enabled(if: deviceSupportsMetal4), arguments: [false, true])
@MainActor
func nodeOpacityBlends(usesShaderMaterial: Bool) throws {
    let quad = SceneGraph.Shape.plane(width: 2, height: 2).metalMesh()
    func flat(_ color: SIMD3<Float>) -> any SceneMaterial {
        if usesShaderMaterial {
            // Facing the camera, rim is the plain color.
            return ShaderMaterial.rim(color: color)
        }
        return BlinnPhongSceneMaterial(ambient: .color(0), diffuse: .color(0), specular: .color(0), shininess: 1, emission: .color(color))
    }
    let root = SceneGraph.Node()
    root.addChild(SceneGraph.Node(transform: .init(translation: [0, 0, 3]), content: .camera(Camera(projection: PerspectiveProjection(verticalAngleOfView: .degrees(40))))))
    let fader = root.addChild(SceneGraph.Node(transform: .init(translation: [0, 0, 0.5])))
    fader.opacity = 0.5
    fader.addChild(SceneGraph.Node(content: .mesh(quad, material: flat([1, 0, 0]))))
    root.addChild(SceneGraph.Node(content: .mesh(quad, material: flat([0, 0, 1]))))
    let renderer = try OffscreenRenderer(size: CGSize(width: 16, height: 16))
    let renderers: [any MaterialRenderer] = [BlinnPhongMaterialRenderer(ambientLightColor: .zero), ShaderMaterialRenderer()]
    let texture = try renderer.render(SceneGraphElement(sceneGraph: SceneGraph(root: root), aspectRatio: 1, renderers: renderers)).texture
    var value = SIMD4<UInt8>.zero
    texture.getBytes(&value, bytesPerRow: 4, from: MTLRegionMake2D(8, 8, 1, 1), mipmapLevel: 0)
    // BGRA.
    #expect(value.z > 100 && value.x > 100)
}
