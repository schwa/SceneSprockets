import DemoKit
import SwiftUI

// DemoKit needs one type per demo. Each type owns its Demo; DemoCatalog.demos is built from this list (#116).
public enum SceneGraphDemos {
    // Computed, not stored: arrays of metatypes are not Sendable, so stored globals would not be concurrency-safe.
    nonisolated static var catalog: [any CatalogDemoView.Type] {
        // Only the keynote for now (#443); the other scenes are test scenes in the test target.
        [KeynoteDemoView.self]
    }

    // Catalog demos plus demos with their own SwiftUI layout, which DemoCatalog (single-scene, renderable from the CLI)
    // cannot describe. TreeAppreciatorDemoView is left out for now (#443).
    public static var all: [any DemoView.Type] {
        catalog.map { $0 } // swiftlint:disable:this array_init - upcasts the element type
    }
}

// The whole demo app as one scene, so apps need not depend on DemoKit themselves.
public struct SceneGraphDemosScene: Scene {
    public init() {
    }

    public var body: some Scene {
        DemoPickerScene(demos: SceneGraphDemos.all)
            .commands {
                DemosCommandMenu()
            }
        #if os(macOS)
        PresenterNotesWindow()
        #endif
        #if os(visionOS)
        SceneDemoImmersiveSpace()
        #endif
    }
}

protocol CatalogDemoView: DemoView {
    nonisolated static var demo: Demo { get }
}

extension CatalogDemoView {
    static var metadata: DemoMetadata {
        catalogMetadata
    }

    static var catalogMetadata: DemoMetadata {
        DemoMetadata(id: .init(demo.id), name: demo.title, systemImage: demo.systemImage, description: demo.summary, group: demo.section.rawValue)
    }

    var body: some View {
        SceneDemoView(demo: Self.demo)
    }
}

struct KeynoteDemoView: CatalogDemoView {
    static var metadata: DemoMetadata {
        var metadata = catalogMetadata
        metadata.showsDescriptionButton = false
        return metadata
    }

    nonisolated static let demo = Demo(id: "keynote", title: "Introduction to SceneSprockets", systemImage: "play.rectangle", section: .basics, summary: "A keynote-style tour built from scene graph features. Arrow keys or click to move between slides; turn on Auto-advance in the inspector.") { KeynoteDemo() }
}

struct TreeAppreciatorDemoView: DemoView {
    static let metadata = DemoMetadata(id: .init("tree-appreciator"), name: "Tree Appreciator", systemImage: "tree", description: "A spot-the-difference game: two procedurally grown trees side by side with a shared camera, seasonal palettes and particles.", group: DemoSection.basics.rawValue)

    var body: some View {
        TreeAppreciatorView()
    }
}
