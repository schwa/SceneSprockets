import CoreGraphics
import Foundation
import ImageIO
import Metal
import MetalSprockets
import MetalSprocketsPBR
import SceneSprockets
import SceneSprocketsBlinnPhong
import SceneSprocketsGizmos
import SceneSprocketsPBR
import SceneSprocketsShaderMaterial
import UniformTypeIdentifiers

// Renders a demo offscreen, without a window: steps it `frames` times at 60 Hz (update, actions, constraints) from
// its initial camera, then draws one frame, with shadows and fog if the demo uses them.
public enum DemoSnapshot {
    public enum Failure: Error, CustomStringConvertible {
        case unknownDemo(String)
        case imageCreationFailed

        public var description: String {
            switch self {
            case .unknownDemo(let id): "No demo with id '\(id)'. Known ids: \(DemoCatalog.demos.map(\.id).joined(separator: ", "))"
            case .imageCreationFailed: "Could not create the image"
            }
        }
    }

    @MainActor
    // Renders `frames` frames one after another, each waiting for the GPU, and returns each frame's wall time in
    // seconds (scene update, encoding and GPU). The first `warmUp` frames are rendered but not timed.
    public static func benchmark(demoID: String, width: Int = 1_280, height: Int = 800, frames: Int = 120, warmUp: Int = 10, configure: (DemoScene) -> Void = { _ in }) throws -> [Double] {
        guard let demo = DemoCatalog.demos.first(where: { $0.id == demoID }) else {
            throw Failure.unknownDemo(demoID)
        }
        let scene = demo.make()
        configure(scene)
        let renderer = try OffscreenRenderer(size: CGSize(width: width, height: height), colorUsage: Shadows.requiredColorUsage, depthUsage: Shadows.requiredDepthUsage)
        let deltaTime: Float = 1 / 60
        var times: [Double] = []
        for frame in 0..<(warmUp + frames) {
            let start = ContinuousClock.now
            scene.update(time: Float(frame) * deltaTime, deltaTime: deltaTime)
            scene.sceneGraph.advanceActions(by: deltaTime)
            scene.sceneGraph.advanceParticles(by: deltaTime)
            scene.sceneGraph.applyConstraints(pointOfView: scene.initialCameraMatrix, deltaTime: deltaTime)
            let sceneCamera = scene.usesSceneCamera ? scene.sceneGraph.cameraNodes().first?.worldTransform : nil
            let element = SceneGraphElement(sceneGraph: scene.sceneGraph, cameraMatrix: sceneCamera ?? scene.initialCameraMatrix, aspectRatio: Float(width) / Float(height), renderers: scene.renderers, shadows: scene.shadows, debugMode: scene.debugMode)
            _ = try renderer.render(element)
            let elapsed = ContinuousClock.now - start
            if frame >= warmUp {
                times.append(Double(elapsed.components.seconds) + Double(elapsed.components.attoseconds) * 1e-18)
            }
        }
        return times
    }

    @MainActor
    public static func render(demoID: String, width: Int = 1_280, height: Int = 800, frames: Int = 60, values: [String: Float] = [:], configure: (DemoScene) -> Void = { _ in }) throws -> CGImage {
        guard let demo = DemoCatalog.demos.first(where: { $0.id == demoID }) else {
            throw Failure.unknownDemo(demoID)
        }
        return try render(demo: demo, width: width, height: height, frames: frames, values: values, configure: configure)
    }

    // As render(demoID:), for a demo the app does not list, such as a test scene.
    @MainActor
    public static func render(demo: Demo, width: Int = 1_280, height: Int = 800, frames: Int = 60, values: [String: Float] = [:], configure: (DemoScene) -> Void = { _ in }) throws -> CGImage {
        let scene = demo.make()
        scene.values.merge(values) { $1 }
        configure(scene)
        let renderer = try OffscreenRenderer(size: CGSize(width: width, height: height), colorUsage: Shadows.requiredColorUsage, depthUsage: Shadows.requiredDepthUsage)
        let outline = SelectionOutline()
        func makeElement() throws -> AnyElement {
            try frameElement(scene, width: width, height: height, outline: outline)
        }
        let deltaTime: Float = 1 / 60
        for frame in 0..<frames {
            scene.update(time: Float(frame) * deltaTime, deltaTime: deltaTime)
            scene.sceneGraph.advanceActions(by: deltaTime)
            scene.sceneGraph.advanceParticles(by: deltaTime)
            scene.sceneGraph.applyConstraints(pointOfView: scene.initialCameraMatrix, deltaTime: deltaTime)
            // Particles simulate on the GPU one step per rendered frame, so draw the frames before the last too.
            if frame < frames - 1, scene.sceneGraph.hasParticleSystems {
                _ = try renderer.render(try makeElement())
            }
        }
        return try image(from: try renderer.render(try makeElement()).texture, width: width, height: height)
    }

    // Steps a demo like render(...) and renders every frame offscreen, handing each frame's image to `frame` until it
    // returns false.
    @MainActor
    public static func stream(demoID: String, width: Int, height: Int, frameRate: Double = 30, values: [String: Float] = [:], configure: (DemoScene) -> Void = { _ in }, frame: (CGImage) throws -> Bool) throws {
        guard let demo = DemoCatalog.demos.first(where: { $0.id == demoID }) else {
            throw Failure.unknownDemo(demoID)
        }
        let scene = demo.make()
        scene.values.merge(values) { $1 }
        configure(scene)
        let renderer = try OffscreenRenderer(size: CGSize(width: width, height: height), colorUsage: Shadows.requiredColorUsage, depthUsage: Shadows.requiredDepthUsage)
        let outline = SelectionOutline()
        let deltaTime = Float(1 / frameRate)
        var frameIndex = 0
        while true {
            let start = ContinuousClock.now
            scene.update(time: Float(frameIndex) * deltaTime, deltaTime: deltaTime)
            scene.sceneGraph.advanceActions(by: deltaTime)
            scene.sceneGraph.advanceParticles(by: deltaTime)
            scene.sceneGraph.applyConstraints(pointOfView: scene.initialCameraMatrix, deltaTime: deltaTime)
            let texture = try renderer.render(try frameElement(scene, width: width, height: height, outline: outline)).texture
            guard try frame(try image(from: texture, width: width, height: height)) else {
                return
            }
            frameIndex += 1
            let remaining = Duration.seconds(1 / frameRate) - (ContinuousClock.now - start)
            if remaining > .zero {
                Thread.sleep(forTimeInterval: Double(remaining.components.seconds) + Double(remaining.components.attoseconds) * 1e-18)
            }
        }
    }

    static func image(from texture: MTLTexture, width: Int, height: Int) throws -> CGImage {
        let bytesPerRow = width * 4
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue),
              let data = context.data
        else {
            throw Failure.imageCreationFailed
        }
        texture.getBytes(data, bytesPerRow: bytesPerRow, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        guard let image = context.makeImage() else {
            throw Failure.imageCreationFailed
        }
        return image
    }

    // One frame of a demo as SceneView draws it: the scene, then, when a node is selected, its outline (if the demo
    // shows one) and the transform gizmo.
    @MainActor
    static func frameElement(_ scene: DemoScene, width: Int, height: Int, outline: SelectionOutline) throws -> AnyElement {
        let cameraNode = scene.usesSceneCamera ? scene.sceneGraph.cameraNodes().first : nil
        let cameraMatrix = cameraNode?.worldTransform ?? scene.initialCameraMatrix
        let selected = scene.selectedNode
        let camera = cameraNode?.camera ?? Camera.default
        let size = SIMD2<Float>(Float(width), Float(height))
        let viewport = Viewport(cameraMatrix: cameraMatrix, camera: camera, viewSize: size, drawableSize: size)
        // Editor aids draw with the scene, depth-tested against it, as SceneView's decorations do.
        let decorations = try scene.editorGizmosElement(viewport: viewport)
        let element = SceneGraphElement(sceneGraph: scene.sceneGraph, cameraMatrix: cameraMatrix, aspectRatio: Float(width) / Float(height), renderers: scene.renderers, shadows: scene.shadows, storesDepth: selected != nil && scene.showsSelectionOutline, decorations: decorations.map { element in { _ in element } }, debugMode: scene.debugMode)
        guard let selected else {
            return element.eraseToAnyElement()
        }
        let outlineElement = try scene.overlayElement(viewport: viewport, outline: outline)
        let gizmoOverlay = try TransformGizmo(target: selected, mode: scene.gizmoMode ?? .translate).overlay(viewport: viewport)
        return try MetalSprockets.Group {
            element
            if let outlineElement {
                outlineElement
            }
            if let gizmoOverlay {
                ManipulatorOverlayPass(content: gizmoOverlay)
            }
        }
        .eraseToAnyElement()
    }

    // Records `seconds` of a demo to a movie at `frameRate`, stepping it one frame at a time like render(...). Calls
    // `progress` with each frame index.
    @MainActor
    public static func video(
        demoID: String,
        to url: URL,
        width: Int = 1_920,
        height: Int = 1_080,
        seconds: Double,
        frameRate: Double = 60,
        values: [String: Float] = [:],
        configure: (DemoScene) -> Void = { _ in },
        progress: (_ frame: Int, _ frameCount: Int) -> Void = { _, _ in }
    ) async throws {
        guard let demo = DemoCatalog.demos.first(where: { $0.id == demoID }) else {
            throw Failure.unknownDemo(demoID)
        }
        let scene = demo.make()
        scene.values.merge(values) { $1 }
        configure(scene)
        // The scene's post passes (shadow mask, fog, AO, soft particles) read and write the targets outside the pass.
        let renderer = try OffscreenVideoRenderer(
            size: CGSize(width: width, height: height),
            frameRate: frameRate,
            outputURL: url,
            pixelFormat: .bgra8Unorm_srgb,
            colorUsage: Shadows.requiredColorUsage,
            depthUsage: Shadows.requiredDepthUsage,
            clearDepth: 0
        )
        let deltaTime = Float(1 / frameRate)
        let frameCount = Int((seconds * frameRate).rounded())
        let outline = SelectionOutline()
        for frame in 0..<frameCount {
            scene.update(time: Float(frame) * deltaTime, deltaTime: deltaTime)
            scene.sceneGraph.advanceActions(by: deltaTime)
            scene.sceneGraph.advanceParticles(by: deltaTime)
            scene.sceneGraph.applyConstraints(pointOfView: scene.initialCameraMatrix, deltaTime: deltaTime)
            try await renderer.render(try frameElement(scene, width: width, height: height, outline: outline))
            progress(frame, frameCount)
        }
        try await renderer.finalize()
    }

    // Steps a demo `frames` times like render(...), then saves its scene graph as a .scenesprocketsd package.
    // Returns the archive's warnings.
    @MainActor
    public static func save(demoID: String, to url: URL, frames: Int = 60, values: [String: Float] = [:], configure: (DemoScene) -> Void = { _ in }) throws -> [String] {
        guard let demo = DemoCatalog.demos.first(where: { $0.id == demoID }) else {
            throw Failure.unknownDemo(demoID)
        }
        return try save(demo: demo, to: url, frames: frames, values: values, configure: configure)
    }

    // As save(demoID:), for a demo the app does not list, such as a test scene.
    @MainActor
    public static func save(demo: Demo, to url: URL, frames: Int = 60, values: [String: Float] = [:], configure: (DemoScene) -> Void = { _ in }) throws -> [String] {
        let scene = demo.make()
        scene.values.merge(values) { $1 }
        configure(scene)
        let deltaTime: Float = 1 / 60
        for frame in 0..<frames {
            scene.update(time: Float(frame) * deltaTime, deltaTime: deltaTime)
            scene.sceneGraph.advanceActions(by: deltaTime)
            scene.sceneGraph.applyConstraints(pointOfView: scene.initialCameraMatrix, deltaTime: deltaTime)
        }
        return try archive.write(scene.sceneGraph, to: url)
    }

    // Generated meshes (dice, gears) are saved as glTF (#158).
    static var archive: Archive {
        Archive(materialTypes: [BlinnPhongSceneMaterial.self, PBRSceneMaterial.self, ShaderMaterial.self], environmentMapTypes: [LightingEnvironment.self], meshCodec: GLTFMeshCodec())
    }

    public static func writePNG(_ image: CGImage, to url: URL) throws {
        guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
            throw Failure.imageCreationFailed
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else {
            throw Failure.imageCreationFailed
        }
    }
}
