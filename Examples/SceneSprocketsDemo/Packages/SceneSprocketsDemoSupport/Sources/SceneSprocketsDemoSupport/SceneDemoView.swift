import DemoKit
import MetalSprockets
import MetalSprocketsUI
import SceneSprockets
import SceneSprocketsGizmos
import simd
import SwiftUI

// Renders one demo. The demo's scene is built the first time the body runs, not in init (#489).
public struct SceneDemoView: View {
    let demo: Demo
    @State private var session = LazyState<DemoSession>()

    public init(demo: Demo) {
        self.demo = demo
    }

    // The scene, if the body has run.
    var builtScene: DemoScene? {
        session.builtValue?.scene
    }

    public var body: some View {
        let session = session.value { DemoSession(demo: demo) }
        SceneDemoContentView(scene: session.scene, delegate: session.delegate)
    }
}

// A demo's scene and what forwards SceneView's updates to it.
@MainActor
struct DemoSession {
    let scene: DemoScene
    let delegate: DemoSceneDelegate

    init(demo: Demo) {
        scene = demo.make()
        delegate = DemoSceneDelegate(scene: scene)
    }
}

// One demo in a SceneView with playback controls, frame timing and an inspector.
struct SceneDemoContentView: View {
    let scene: DemoScene
    let delegate: DemoSceneDelegate
    @State private var cameraMatrix: simd_float4x4?
    @State private var frameTiming = FrameTimingModel()
    // Moves, rotates and scales the selected node (#154).
    @State private var gizmo = TransformGizmo()
    @State private var gizmoMode = TransformGizmo.Mode.translate
    @State private var gizmoSpace = TransformGizmo.Space.world
    @State private var selectionOutline = SelectionOutline()
    // The scene is also drawn in the immersive space (#385); this view pauses so it is advanced only once per frame.
    @State private var isImmersive = false
    // FPS, frame timing and scene counts (#131). Remembered across launches.
    @AppStorage("showsStatistics") private var showsStatistics = false
    // On small screens the code sample covers the scene, so it shows only when asked for.
    @State private var showsCodeSample = false
    // The safe area the scene draws under, so the statistics stay clear of the toolbar and status bar.
    @State private var safeAreaInsets = EdgeInsets()
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var isCompact: Bool {
        horizontalSizeClass == .compact || verticalSizeClass == .compact
    }

    init(scene: DemoScene, delegate: DemoSceneDelegate) {
        self.scene = scene
        self.delegate = delegate
        _cameraMatrix = State(initialValue: scene.initialCameraMatrix)
    }

    var body: some View {
        DemoSceneContent(scene: scene, delegate: delegate, isImmersive: isImmersive, showsStatistics: showsStatistics, statisticsInsets: safeAreaInsets, cameraMatrix: $cameraMatrix, gizmo: gizmo, selectionOutline: selectionOutline)
        .background {
            if let background = scene.viewBackground {
                background
            }
        }
        // Fill the window behind the navigation bar and home indicator, so no bands show around the scene. On macOS,
        // stop at the sidebar and inspector, so demos framed for the scene view are not hidden under them (#629).
        #if os(macOS)
        .ignoresSafeArea(edges: .vertical)
        #else
        .ignoresSafeArea()
        #endif
        .onGeometryChange(for: EdgeInsets.self) { $0.safeAreaInsets } action: { safeAreaInsets = $0 }
        #if os(iOS)
        // An inline title keeps the top safe area to the toolbar's height, so the statistics sit just below it.
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onFrameTimingChange { frameTiming.statistics = $0 }
        .onChange(of: scene.selectedNodeID, initial: true) {
            gizmo.target = scene.selectedNode
        }
        .onChange(of: gizmoMode, initial: true) {
            gizmo.mode = gizmoMode
        }
        .onChange(of: scene.gizmoMode) {
            if let mode = scene.gizmoMode {
                gizmo.mode = mode
            }
        }
        .onChange(of: gizmoSpace, initial: true) {
            gizmo.space = gizmoSpace
        }
        .overlay(alignment: .topTrailing) {
            if showsStatistics {
                FrameTimingBadge(model: frameTiming)
            }
        }
        // The keynote's code sample for the current slide (#630).
        .overlay(alignment: .bottom) {
            if !isCompact || showsCodeSample {
                CodeSamples(scene: scene)
            }
        }
        .toolbar {
            ForEach(scene.actions) { action in
                Button(action.name, systemImage: action.systemImage) {
                    action.perform()
                }
                .keyboardShortcut(action.shortcut.map { KeyboardShortcut($0, modifiers: []) })
            }
            if scene.showsGizmoControls {
            #if os(iOS)
                // A segmented picker crowds an iPhone's toolbar; a menu holds the gizmo choices instead.
                Menu("Gizmo", systemImage: "move.3d") {
                    Picker("Gizmo", selection: $gizmoMode) {
                        Label("Move", systemImage: "arrow.up.and.down.and.arrow.left.and.right").tag(TransformGizmo.Mode.translate)
                        Label("Rotate", systemImage: "arrow.clockwise").tag(TransformGizmo.Mode.rotate)
                        Label("Scale", systemImage: "arrow.up.left.and.arrow.down.right").tag(TransformGizmo.Mode.scale)
                    }
                    .help("Select a node, then drag the gizmo's handles")
                    Picker("Space", selection: $gizmoSpace) {
                        Text("World").tag(TransformGizmo.Space.world)
                        Text("Local").tag(TransformGizmo.Space.local)
                    }
                }
            #else
                Picker("Gizmo", selection: $gizmoMode) {
                    Label("Move", systemImage: "arrow.up.and.down.and.arrow.left.and.right").tag(TransformGizmo.Mode.translate)
                    Label("Rotate", systemImage: "arrow.clockwise").tag(TransformGizmo.Mode.rotate)
                    Label("Scale", systemImage: "arrow.up.left.and.arrow.down.right").tag(TransformGizmo.Mode.scale)
                }
                .pickerStyle(.segmented)
                .help("Select a node, then drag the gizmo's handles")
                Picker("Space", selection: $gizmoSpace) {
                    Text("World").tag(TransformGizmo.Space.world)
                    Text("Local").tag(TransformGizmo.Space.local)
                }
            #endif
            }
            if isCompact, scene.codeSample != nil {
                Toggle("Code", systemImage: "chevron.left.forwardslash.chevron.right", isOn: $showsCodeSample)
            }
            Toggle("Statistics", systemImage: "speedometer", isOn: $showsStatistics)
                .help("Show FPS, frame timing and scene counts")
            #if os(visionOS)
            ImmersiveSceneToggle(scene: scene, isImmersive: $isImmersive)
            #endif
            if !scene.usesSceneCamera {
                Button("Reset Camera", systemImage: "camera.viewfinder") {
                    cameraMatrix = scene.initialCameraMatrix
                }
            }
        }
        // DemoKit shows this in its own inspector, with a toolbar button to toggle it.
        .demoConfiguration {
            DemoInspectorView(scene: scene)
        }
    }
}

// The demo's SceneView. While the immersive space shows the scene (#385), the window draws nothing, so the scene is
// drawn once. Its own view, not a property of SceneDemoContentView (#493).
private struct DemoSceneContent: View {
    let scene: DemoScene
    let delegate: DemoSceneDelegate
    let isImmersive: Bool
    let showsStatistics: Bool
    let statisticsInsets: EdgeInsets
    @Binding var cameraMatrix: simd_float4x4?
    let gizmo: TransformGizmo
    let selectionOutline: SelectionOutline
    @State private var viewSize = CGSize.zero

    // The expanded statistics spread out in a row when the view is wide enough for the whole row (about 870 points
    // with its padding, from its leading inset), or too short for the tall column (about 620 points); otherwise a
    // tall column.
    private var statisticsLayout: SceneStatisticsLayout {
        let width = viewSize.width - statisticsInsets.leading
        let height = viewSize.height - statisticsInsets.top - statisticsInsets.bottom
        return width >= 870 || height < 620 ? .wide : .tall
    }
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        if isImmersive {
            ContentUnavailableView("Showing in Immersive Space", systemImage: "visionpro", description: Text("Exit Immersive to see the scene here."))
        } else {
            SceneView(scene.sceneGraph, renderers: scene.renderers)
                .sceneCameraControl(!scene.usesSceneCamera)
                .sceneDelegate(delegate)
                .sceneShadows(scene.shadows)
                .sceneCamera(matrix: scene.usesSceneCamera ? .constant(nil) : $cameraMatrix)
                .sceneHitTestOptions(.init(categoryBitMask: scene.pickCategoryBitMask))
                .sceneManipulator(gizmo)
                .sceneDebugMode(scene.debugMode)
                .sceneStatistics(showsStatistics, alignment: .topLeading, insets: statisticsInsets, layout: statisticsLayout)
                .onSceneTap { hit in
                    scene.pick(hit)
                }
                .sceneOverlay(scene.showsSelectionOutline || !scene.displayGizmos.isEmpty ? { @MainActor @Sendable [scene, selectionOutline] viewport in
                    try scene.overlayElement(viewport: viewport, outline: selectionOutline)
                } : nil)
                .sceneDecorations(id: scene.editorGizmos.rawValue, scene.editorGizmos.isEmpty ? nil : { [scene, displayScale] context, drawableSize in
                    // Sized in view points, like hit testing.
                    let viewport = Viewport(cameraMatrix: context.cameraMatrix, projectionMatrix: context.projectionMatrix, viewSize: drawableSize / Float(displayScale), drawableSize: drawableSize)
                    return try scene.editorGizmosElement(viewport: viewport)
                })
                .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                    viewSize = size
                    if size.height > 0 {
                        scene.viewAspectRatio = Float(size.width / size.height)
                    }
                }
        }
    }
}

// Frame timing changes every frame. It lives in an object, so only the badge that reads it updates, not the whole
// demo view (#475).
@MainActor
@Observable
final class FrameTimingModel {
    var statistics: FrameTimingStatistics?
}

struct FrameTimingBadge: View {
    let model: FrameTimingModel

    var body: some View {
        if let statistics = model.statistics {
            FrameTimingView(statistics: statistics, options: .all)
                .padding()
        }
    }
}

// Forwards SceneView's per-frame update to the demo.
final class DemoSceneDelegate: ViewDelegate {
    let scene: DemoScene

    init(scene: DemoScene) {
        self.scene = scene
    }

    func sceneView(updateAtTime time: Float, deltaTime: Float) {
        scene.update(time: time, deltaTime: deltaTime)
    }
}

// The demo's code samples. A demo that places them (the keynote) moves them with its slides; otherwise the current
// sample shows at the bottom. Offsets come from the scene each frame, not SwiftUI animation: selectable text is
// UIKit-backed on iOS, and inserted UIKit views skip transitions.
private struct CodeSamples: View {
    let scene: DemoScene
    @State private var width: CGFloat = 0
    @State private var showsSummary = false

    var body: some View {
        // Bottom-aligned, so samples of different heights do not shift when one leaves.
        ZStack(alignment: .bottom) {
            if scene.codeSamplePlacements.isEmpty {
                if let code = scene.codeSample {
                    CodeSampleCard(code: code, summary: nil, showsSummary: $showsSummary)
                        .padding()
                }
            } else {
                ForEach(scene.codeSamplePlacements) { placement in
                    CodeSampleCard(code: placement.code, summary: placement.summary, showsSummary: $showsSummary)
                        .padding()
                        .offset(x: CGFloat(placement.offset) * width)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }
}

// A code sample that a tap swaps for its one-sentence summary, when it has one. macOS has room for both (#669).
private struct CodeSampleCard: View {
    let code: String
    let summary: String?
    @Binding var showsSummary: Bool

    var body: some View {
        if summary == nil {
            CodeSampleView(code: code)
        } else {
            #if os(macOS)
            VStack(spacing: 8) {
                summaryView
                CodeSampleView(code: code)
            }
            #else
            toggleButton
            #endif
        }
    }

    private var toggleButton: some View {
        Button {
            showsSummary.toggle()
        } label: {
            content
        }
        .buttonStyle(.plain)
    }

    private var summaryView: some View {
        Text(summary ?? "")
            .font(.title2)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding()
            .background(Color(white: 0.11).opacity(0.92), in: .rect(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color(white: 0.25), lineWidth: 1))
            .environment(\.colorScheme, .dark)
    }

    @ViewBuilder
    private var content: some View {
        if showsSummary, summary != nil {
            summaryView
        } else {
            CodeSampleView(code: code)
        }
    }
}
