import Foundation
import FirebaseCore
import FirebaseDatabase

enum LOKFirebase {
    static func configure() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
    }

    static var announcementsRef: DatabaseReference {
        Database.database(url: LOKConfig.databaseURL.absoluteString)
            .reference()
            .child(LOKConfig.announcementsPath)
    }
}
