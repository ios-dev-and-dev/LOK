import SwiftUI

@main
struct LOKAdminApp: App {
    init() { LOKFirebase.configure() }

    var body: some Scene {
        WindowGroup { AdminAnnouncementListView() }
    }
}
