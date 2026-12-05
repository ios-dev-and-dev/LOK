
import SwiftUI
import FirebaseDatabase

struct AdminAnnouncementListView: View {
    @State private var announcements: [Announcement] = []
    @State private var showingEditor = false
    @State private var editing: Announcement?
    @State private var status = "管理端尚未設定安全寫入 API"
    @State private var listener: DatabaseHandle?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("免登入管理介面")
                        .font(.headline)

                    Text("目前可即時讀取公告。新增、編輯、刪除需先接上受保護的伺服器端寫入 API，避免資料庫遭任何人直接修改。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("公告") {
                    ForEach(announcements) { item in
                        Button {
                            editing = item
                            showingEditor = true
                        } label: {
                            VStack(alignment: .leading) {
                                Text(item.title)
                                    .font(.headline)

                                Text(item.content)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                        }
                        .tint(.primary)
                    }
                }
            }
            .navigationTitle("LOK 管理員")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editing = nil
                        showingEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(true)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(8)
            }
            .sheet(isPresented: $showingEditor) {
                AdminEditorPlaceholder()
            }
            .onAppear(perform: startListening)
            .onDisappear(perform: stopListening)
        }
    }

    private func startListening() {
        guard listener == nil else { return }

        listener = LOKFirebase.announcementsRef.observe(
            .value
        ) { snapshot in
            announcements = snapshot.children.compactMap {
                guard let child = $0 as? DataSnapshot else {
                    return nil
                }
                return Announcement(snapshot: child)
            }
            .sorted {
                $0.updatedAt > $1.updatedAt
            }
        } withCancel: { error in
            status = "讀取失敗：\(error.localizedDescription)"
        }
    }

    private func stopListening() {
        if let listener {
            LOKFirebase.announcementsRef
                .removeObserver(withHandle: listener)
        }
        listener = nil
    }
}

private struct AdminEditorPlaceholder: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "lock.shield")
                    .font(.system(size: 44))
                    .foregroundStyle(.secondary)

                Text("寫入 API 尚未接線")
                    .font(.title3.bold())

                Text("為了避免任何人繞過 App 修改公告，這個版本不會直接開放 Firebase 公開寫入。完成受保護的伺服器端 API 後，再啟用新增、編輯與刪除。")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
            .navigationTitle("公告編輯")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("關閉") {
                        dismiss()
                    }
                }
            }
        }
    }
}
