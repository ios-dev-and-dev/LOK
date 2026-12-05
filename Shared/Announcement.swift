import Foundation
import FirebaseDatabase

struct Announcement: Identifiable {
    let id: String
    var title: String
    var content: String
    var createdAt: TimeInterval
    var updatedAt: TimeInterval

    init(
        id: String,
        title: String,
        content: String,
        createdAt: TimeInterval,
        updatedAt: TimeInterval
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init?(snapshot: DataSnapshot) {
        guard
            let value = snapshot.value as? [String: Any],
            let title = value["title"] as? String,
            let content = value["content"] as? String
        else {
            return nil
        }

        self.id = snapshot.key
        self.title = title
        self.content = content
        self.createdAt = value["createdAt"] as? TimeInterval ?? 0
        self.updatedAt = value["updatedAt"] as? TimeInterval ?? 0
    }

    var databaseValue: [String: Any] {
        [
            "title": title,
            "content": content,
            "createdAt": createdAt,
            "updatedAt": updatedAt
        ]
    }
}