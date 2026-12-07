import SwiftUI

struct Note: Identifiable, Codable {
    var id = UUID()
    var text = ""
    var modified = Date()
    var title: String { text.split(separator: "\n").first.map(String.init) ?? "New Note" }
}

final class Store: ObservableObject {
    private let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("notes.json")

    // didSet does not fire during init, so loading never triggers a save.
    @Published var notes: [Note] = [] {
        didSet { try? JSONEncoder().encode(notes).write(to: url, options: .atomic) }
    }

    init() {
        if let data = try? Data(contentsOf: url),
           let saved = try? JSONDecoder().decode([Note].self, from: data) {
            notes = saved
        }
    }
}

@main
struct NotesApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                List {
                    ForEach($store.notes) { $note in
                        NavigationLink {
                            TextEditor(text: $note.text)
                                .padding(.horizontal)
                                .navigationBarTitleDisplayMode(.inline)
                                .onChange(of: note.text) { _ in note.modified = Date() }
                        } label: {
                            VStack(alignment: .leading) {
                                Text(note.title).lineLimit(1)
                                Text(note.modified, style: .date)
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { store.notes.remove(atOffsets: $0) }
                }
                .navigationTitle("Notes")
                .toolbar {
                    Button { store.notes.insert(Note(), at: 0) } label: {
                        Image(systemName: "square.and.pencil")
                    }
                    .accessibilityLabel("New note")
                }
            }
        }
    }
}
