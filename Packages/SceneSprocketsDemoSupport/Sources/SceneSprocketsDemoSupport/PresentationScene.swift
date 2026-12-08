import SwiftUI

public enum DemoCatalog {
    public static let keynote = Demo(id: "keynote", title: "Introduction to SceneSprockets", systemImage: "play.rectangle", section: .basics, summary: "A keynote-style tour built from scene graph features. Arrow keys or click to move between slides; turn on Auto-advance in the inspector.") { KeynoteDemo() }

    // Demos the command line can render by id.
    public static let demos: [Demo] = [keynote]
}

// The presentation window, plus the presenter notes window on macOS and the immersive space on visionOS.
public struct PresentationScene: Scene {
    public init() {
    }

    public var body: some Scene {
        WindowGroup(DemoCatalog.keynote.title) {
            PresentationView()
        }
        .commands {
            InspectorCommands()
        }
        #if os(macOS)
        PresenterNotesWindow()
        #endif
        #if os(visionOS)
        SceneDemoImmersiveSpace()
        #endif
    }
}

public struct PresentationView: View {
    public init() {
    }

    public var body: some View {
        NavigationStack {
            SceneDemoView(demo: DemoCatalog.keynote)
        }
    }
}

struct InspectorCommands: Commands {
    @AppStorage(SceneDemoView.showsInspectorKey) private var showsInspector = false

    var body: some Commands {
        CommandGroup(after: .sidebar) {
            Button(showsInspector ? "Hide Inspector" : "Show Inspector") {
                showsInspector.toggle()
            }
            .keyboardShortcut("k", modifiers: .command)
        }
    }
}
