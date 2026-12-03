import SwiftUI

@main
struct LOKApp: App {
    init() { LOKFirebase.configure() }

    var body: some Scene {
        WindowGroup { AnnouncementListView() }
    }
}
