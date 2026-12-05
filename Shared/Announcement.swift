
import SwiftUI
import FirebaseDatabase

struct AnnouncementListView: View {
    @State private var announcements: [Announcement] = []
    @State private var status = "正在連線…"
    @State private var listener: DatabaseHandle?

    var body: some View {
        NavigationStack {
            Group {
                if announcements.isEmpty {
                    emptyView
                } else {
                    announcementList
                }
            }
            .navigationTitle("LOK 布告欄")
            .safeAreaInset(edge: .bottom) {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            }
            .onAppear(perform: startListening)
            .onDisappear(perform: stopListening)
        }
    }

    // MARK: - Empty View

    private var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "text.bullet.rectangle")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)

            Text("目前沒有公告")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("有新公告時，將會自動顯示在這裡")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    // MARK: - Announcement List

    private var announcementList: some View {
        List(announcements) { item in
            NavigationLink {
                AnnouncementDetailView(
                    announcement: item
                )
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title)
                        .font(.headline)

                    Text(item.content)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)

                    Text(
                        Date(
                            timeIntervalSince1970: item.updatedAt
                        ),
                        style: .date
                    )
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                }
                .padding(.vertical, 4)
            }
        }
    }

    // MARK: - Firebase Listener

    private func startListening() {
        guard listener == nil else {
            return
        }

        listener = LOKFirebase.announcementsRef.observe(
            .value
        ) { snapshot in

            let items = snapshot.children
                .allObjects
                .compactMap { $0 as? DataSnapshot }
                .compactMap {
                    Announcement(snapshot: $0)
                }

            announcements = items.sorted {
                $0.updatedAt > $1.updatedAt
            }

            status = "已同步 · \(items.count) 則公告"

        } withCancel: { error in

            status = "讀取失敗：\(error.localizedDescription)"
        }
    }

    // MARK: - Stop Listener

    private func stopListening() {
        if let listener {
            LOKFirebase.announcementsRef
                .removeObserver(withHandle: listener)
        }

        listener = nil
    }
}

// MARK: - Announcement Detail

struct AnnouncementDetailView: View {
    let announcement: Announcement

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(announcement.title)
                    .font(.largeTitle.bold())

                Text(announcement.content)
                    .font(.body)

                Text(
                    "更新時間：\(Date(timeIntervalSince1970: announcement.updatedAt).formatted())"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding()
        }
        .navigationTitle("公告內容")
        .navigationBarTitleDisplayMode(.inline)
    }
}
