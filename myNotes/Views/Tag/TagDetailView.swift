//
//  TagDetailView.swift
//  myNotes
//

import SwiftUI
import SwiftData

struct TagDetailView: View {
    @Environment(\.modelContext) private var modelContext

    let tag: Tag

    var body: some View {
        List {
            ForEach(tag.notes.sorted { $0.createdAt > $1.createdAt }, id: \.id) { note in
                NavigationLink(destination: NoteDetailView(note: note)) {
                    NoteCardView(note: note)
                }
            }
            .onDelete(perform: deleteNotes)
        }
        .listStyle(.plain)
        .navigationTitle("#\(tag.name)")
    }

    private func deleteNotes(offsets: IndexSet) {
        let sortedNotes = tag.notes.sorted { $0.createdAt > $1.createdAt }
        for index in offsets {
            let note = sortedNotes[index]
            ImageStorageService.deleteImages(for: note.id)
            modelContext.delete(note)
        }
    }
}
