@testable import SceneSprocketsDemoSupport

// Scenes that exist only for tests (#443): the app shows only the keynote. They may repeat what keynote slides show;
// the two are kept separate on purpose.
enum TestScenes {
    static let demos: [Demo] = [
        Demo(id: "scenekit-features", title: "SceneKit Features", systemImage: "sparkles", section: .basics, summary: "") { SceneKitFeaturesDemo() },
        Demo(id: "shadows", title: "Shadows", systemImage: "shadow", section: .basics, summary: "") { ShadowsDemo() },
        Demo(id: "many-lights", title: "Many Lights", systemImage: "lightbulb.2", section: .basics, summary: "") { ManyLightsDemo() },
        Demo(id: "sdf", title: "Signed Distance Fields", systemImage: "circle.hexagongrid", section: .basics, summary: "") { SDFDemo() },
        Demo(id: "dice", title: "Dice", systemImage: "dice", section: .basics, summary: "") { DiceDemo() },
        Demo(id: "gears", title: "Gears", systemImage: "gearshape.2", section: .basics, summary: "") { GearsDemo() }
    ]

    // The app's demos and the test scenes.
    static let all = DemoCatalog.demos + demos

    static func demo(_ id: String) throws -> Demo {
        guard let demo = all.first(where: { $0.id == id }) else {
            throw DemoSnapshot.Failure.unknownDemo(id)
        }
        return demo
    }
}
