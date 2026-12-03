import CoreGraphics
import GeometryLite3D
import Metal
import MetalSprockets
@testable import SceneSprockets
import SceneSprocketsBlinnPhong
@testable import SceneSprocketsGizmos
import simd
import Testing

// #406: grid, axes, light and camera icons, and bounds.
@MainActor
struct EditorGizmosTests {
    let camera = Camera(projection: PerspectiveProjection(verticalAngleOfView: .degrees(60)))
    var viewport: Viewport {
        Viewport(cameraMatrix: LookAt(position: [0, 8, 8], target: .zero, up: [0, 1, 0]).cameraMatrix, camera: camera, viewSize: [200, 200], drawableSize: [200, 200])
    }

    // #696: .skeletons draws a bone from each joint to its parent joint, and a mark at each joint.
    @Test
    func skeletonsDrawBonesBetweenJoints() throws {
        let root = SceneGraph.Node()
        let hip = root.addChild(SceneGraph.Node(label: "Hip", transform: .init(translation: [0, 1, 0])))
        let knee = hip.addChild(SceneGraph.Node(label: "Knee", transform: .init(translation: [0, -0.5, 0])))
        let foot = knee.addChild(SceneGraph.Node(label: "Foot", transform: .init(translation: [0, -0.5, 0])))
        let mesh = root.addChild(SceneGraph.Node(label: "Leg"))
        mesh.skin = SceneGraph.Skin(joints: [hip, knee, foot], inverseBindMatrices: Array(repeating: matrix_identity_float4x4, count: 3))
        let graph = SceneGraph(root: root)
        #expect(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .lights).isEmpty)
        let shape = try #require(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .skeletons).first)
        #expect(shape.isOverlay)
        // Hip to knee and knee to foot.
        let joints: [SIMD3<Float>] = [[0, 1, 0], [0, 0.5, 0], [0, 0, 0]]
        func isJoint(_ point: SIMD3<Float>) -> Bool {
            joints.contains { simd_distance($0, point) < 0.001 }
        }
        let bones = shape.lines.filter { $0.count == 2 && isJoint($0[0]) && isJoint($0[1]) }
        #expect(bones.count == 2)
        #expect(bones.contains { Set([$0[0].y, $0[1].y].map { ($0 * 10).rounded() }) == [10, 5] })
        #expect(bones.contains { Set([$0[0].y, $0[1].y].map { ($0 * 10).rounded() }) == [5, 0] })
    }

    // #697: the style sets icon size, grid size and colors, and can tint light icons with their light's color.
    @Test
    func styleSetsSizesAndColors() throws {
        let root = SceneGraph.Node()
        root.addChild(.light(.point(color: [1, 0, 0], intensity: 1), transform: .init(translation: [2, 3, 0])))
        let graph = SceneGraph(root: root)
        var style = EditorGizmos.Style()
        style.iconSize = 96
        style.gridExtent = 4
        style.gridSpacing = 2
        style.gridColor = [0, 1, 0, 1]
        style.tintsLightIcons = true
        let plain = try #require(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .lights).first)
        let styled = try #require(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .lights, style: style).first)
        func extent(_ shape: EditorGizmos.Shape) -> Float {
            shape.lines.flatMap(\.self).map { simd_distance($0, [2, 3, 0]) }.max() ?? 0
        }
        #expect(abs(extent(styled) - 2 * extent(plain)) < 0.001)
        #expect(styled.color.x == 1 && styled.color.y == 0 && styled.color.z == 0)
        #expect(plain.color == EditorGizmos.Style().iconColor)
        let grid = try #require(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .grid, style: style).first)
        #expect(grid.color == [0, 1, 0, 1])
        #expect(grid.lines.flatMap(\.self).allSatisfy { abs($0.x) <= 4 && abs($0.z) <= 4 })
        // 2 lines each side of 0, plus 0, each way.
        #expect(grid.lines.count == 10)
    }

    // #698: a spot light's icon is in scale with the other light icons, not several times longer.
    @Test
    func spotIconIsInScaleWithOtherLightIcons() {
        func extent(_ light: Light) -> Float {
            EditorGizmos.lightLines(light, length: 1, showsRange: false).flatMap(\.self).map { simd_length($0) }.max() ?? 0
        }
        let spot = extent(.spot(color: [1, 1, 1], intensity: 1, innerConeAngle: .pi / 8, outerConeAngle: .pi / 5))
        let directional = extent(Light(type: .directional, color: [1, 1, 1], intensity: 1))
        #expect(spot <= directional)
    }

    @Test
    func shapesForEachOption() throws {
        let root = SceneGraph.Node()
        let light = root.addChild(.light(.point(intensity: 1), transform: .init(translation: [2, 3, 0])))
        root.addChild(.camera(.default, transform: .init(translation: [-2, 1, 4])))
        let box = root.addChild(SceneGraph.Node(shape: .box(width: 2, height: 1, length: 1), material: BlinnPhongSceneMaterial(color: [1, 1, 1]), transform: .init(translation: [0, 0.5, 0])))
        let graph = SceneGraph(root: root)

        #expect(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: []).isEmpty)
        let grid = EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .grid)
        // 21 lines each way, all on y = 0.
        #expect(grid.first?.lines.count == 42)
        #expect(grid.flatMap(\.lines).flatMap(\.self).allSatisfy { $0.y == 0 })
        #expect(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .axes).count == 3)
        let icons = EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .lightsAndCameras)
        #expect(icons.count == 2 && icons.allSatisfy(\.isOverlay))
        // Lights and cameras can be shown on their own. The range circle of a point light is a separate option.
        let rangedRoot = SceneGraph.Node()
        var ranged = Light.point(intensity: 1)
        ranged.range = 5
        rangedRoot.addChild(.light(ranged))
        let rangedGraph = SceneGraph(root: rangedRoot)
        let withoutRange = try #require(EditorGizmos.shapes(sceneGraph: rangedGraph, viewport: viewport, options: .lights).first)
        let withRange = try #require(EditorGizmos.shapes(sceneGraph: rangedGraph, viewport: viewport, options: [.lights, .lightRanges]).first)
        #expect(withRange.lines.count == withoutRange.lines.count + 1)
        #expect(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .lights).map { $0.node === light } == [true])
        #expect(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .cameras).map { $0.node === light } == [false])
        // Bounds only for selected nodes, in world space around the box.
        #expect(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .bounds).isEmpty)
        let bounds = try #require(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .bounds, selected: [box.id]).first)
        let points = bounds.lines.flatMap(\.self)
        #expect(points.allSatisfy { abs($0.x) <= 1.001 && $0.y >= -0.001 && $0.y <= 1.001 && abs($0.z) <= 0.501 })
        #expect(bounds.lines.count == 6)

        // Clicking on the light's icon picks it; empty space picks nothing.
        let lightIcon = try #require(icons.first { $0.node === light })
        let onIcon = try #require(viewport.project(lightIcon.lines[0][0]))
        #expect(EditorGizmos.hitTest(SIMD2(onIcon.x, onIcon.y), sceneGraph: graph, viewport: viewport) === light)
        #expect(EditorGizmos.hitTest([2, 2], sceneGraph: graph, viewport: viewport) == nil)
    }

    // #619: dragging a path point's handle moves that point, in the node's space, and leaves the others.
    @Test
    func pathPointGizmoMovesAPoint() throws {
        let root = SceneGraph.Node()
        let pathNode = root.addChild(SceneGraph.Node(label: "Path", transform: .init(translation: [0, 1, 0])))
        let original: [SIMD3<Float>] = [[-2, 0, 0], [0, 0, -1], [2, 0, 0]]
        pathNode.path = SceneGraph.Spline(points: original, isClosed: true)
        _ = SceneGraph(root: root)
        let gizmo = PathPointGizmo(target: pathNode)
        let start = try #require(viewport.project([0, 1, -1]))
        let point = SIMD2(start.x, start.y)
        #expect(gizmo.hitTest(point, viewport: viewport))
        #expect(gizmo.hoveredIndex == 1)
        #expect(!gizmo.hitTest(point + [40, 40], viewport: viewport))
        gizmo.beginDrag(at: point, viewport: viewport)
        #expect(gizmo.activeIndex == 1)
        // Right on screen is +X in the world for this camera.
        gizmo.drag(to: point + [30, 0], viewport: viewport)
        gizmo.endDrag()
        let path = try #require(pathNode.path)
        #expect(path.isClosed)
        #expect(path.points[0] == original[0] && path.points[2] == original[2])
        #expect(path.points[1].x > 0.1, "\(path.points[1])")
        #expect(abs(path.points[1].y - original[1].y) < 0.05 + abs(path.points[1].x) && gizmo.activeIndex == nil)
        #expect(try gizmo.overlay(viewport: viewport) != nil)
    }

    // #619: in a group, a drag on a path point goes to the path gizmo, not the transform gizmo below it.
    @Test
    func manipulatorGroupGivesTheDragToTheFirstThatClaimsIt() throws {
        let root = SceneGraph.Node()
        let pathNode = root.addChild(SceneGraph.Node(label: "Path"))
        pathNode.path = SceneGraph.Spline(points: [[0, 0, 0], [2, 0, 0]])
        _ = SceneGraph(root: root)
        let pathGizmo = PathPointGizmo(target: pathNode)
        let transformGizmo = TransformGizmo(target: pathNode)
        let group = ManipulatorGroup([pathGizmo, transformGizmo])
        let onPoint = try #require(viewport.project([2, 0, 0]))
        let point = SIMD2(onPoint.x, onPoint.y)
        #expect(group.hitTest(point, viewport: viewport))
        group.beginDrag(at: point, viewport: viewport)
        group.drag(to: point + [0, -30], viewport: viewport)
        group.endDrag()
        // The point moved; the node did not.
        #expect(pathNode.path?.points[1] != [2, 0, 0])
        #expect(pathNode.transform.translation == .zero)
        #expect(try group.overlay(viewport: viewport) != nil)
    }

    // #617: gridTransform moves the grid and axes.
    @Test
    func gridTransformMovesGridAndAxes() throws {
        let graph = SceneGraph(root: SceneGraph.Node())
        let offset = Transform3D(translation: [100, 0, 0]).matrix
        let shapes = EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: [.grid, .axes], gridTransform: offset)
        let points = shapes.flatMap(\.lines).flatMap(\.self)
        #expect(!points.isEmpty && points.allSatisfy { abs($0.x - 100) <= EditorGizmos.gridExtent + 1e-3 })
        let xAxis = try #require(shapes.first { $0.color.x == 1 }?.lines.first)
        #expect(xAxis.first == [100, 0, 0])
    }

    // #607: a node's path is drawn in world space, moves with the node, and picks the node when clicked.
    @Test
    func pathsAreDrawnAndPicked() throws {
        let root = SceneGraph.Node()
        let pathNode = root.addChild(SceneGraph.Node(label: "Path", transform: .init(translation: [0, 1, 0])))
        pathNode.path = SceneGraph.Spline(points: [[-2, 0, 0], [0, 0, -1], [2, 0, 0]])
        let graph = SceneGraph(root: root)
        let shape = try #require(EditorGizmos.shapes(sceneGraph: graph, viewport: viewport, options: .paths).first)
        #expect(shape.node === pathNode && shape.isOverlay)
        let line = try #require(shape.lines.first)
        #expect(simd_distance(try #require(line.first), SIMD3<Float>(-2, 1, 0)) < 1e-4)
        #expect(simd_distance(try #require(line.last), SIMD3<Float>(2, 1, 0)) < 1e-4)
        let onPath = try #require(viewport.project(line[line.count / 2]))
        #expect(EditorGizmos.hitTest(SIMD2(onPath.x, onPath.y), sceneGraph: graph, viewport: viewport) === pathNode)
    }

    // The grid draws, and scene geometry in front of it hides it.
    @Test(.enabled(if: deviceSupportsMetal4))
    func gridDrawsBehindGeometry() throws {
        func render(withBox: Bool) throws -> (center: SIMD4<UInt8>, gridPixels: Int) {
            let root = SceneGraph.Node()
            root.addChild(SceneGraph.Node(transform: Transform3D(storing: viewport.cameraMatrix), content: .camera(camera)))
            if withBox {
                root.addChild(SceneGraph.Node(shape: .box(width: 3, height: 3, length: 3), material: BlinnPhongSceneMaterial(ambient: .color(0), diffuse: .color(0), specular: .color(0), shininess: 1, emission: .color([0, 0, 1]))))
            }
            let graph = SceneGraph(root: root)
            let viewport = self.viewport
            let element = SceneGraphElement(sceneGraph: graph, aspectRatio: 1, renderers: [BlinnPhongMaterialRenderer(ambientLightColor: .zero)]) { _ in
                try EditorGizmos.element(sceneGraph: graph, viewport: viewport, options: [.grid])
            }
            let texture = try OffscreenRenderer(size: CGSize(width: 200, height: 200)).render(element).texture
            var pixels = [SIMD4<UInt8>](repeating: .zero, count: 200 * 200)
            texture.getBytes(&pixels, bytesPerRow: 800, from: MTLRegionMake2D(0, 0, 200, 200), mipmapLevel: 0)
            // BGRA: grid lines have red and green lit; the box is pure blue. The upper middle of the view is where
            // the box stands, and only grid lines behind it could appear there.
            var behindBox = 0
            for row in 72..<100 {
                for column in 82..<118 where pixels[row * 200 + column].y > 40 && pixels[row * 200 + column].z > 40 {
                    behindBox += 1
                }
            }
            return (pixels[85 * 200 + 100], behindBox)
        }
        let open = try render(withBox: false)
        let covered = try render(withBox: true)
        #expect(open.gridPixels > 50, "\(open.gridPixels)")
        // The box hides the grid lines behind it.
        #expect(covered.gridPixels == 0, "\(covered.gridPixels)")
        #expect(covered.center.x > 200 && covered.center.y < 40, "\(covered.center)")
    }
}
