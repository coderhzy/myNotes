//
//  TimelineView.swift
//  myNotes
//

import SwiftUI
import SwiftData

struct TimelineView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.createdAt, order: .reverse) private var notes: [Note]
    @Query private var tags: [Tag]

    @State private var searchText = ""
    @State private var selectedTag: Tag?
    @State private var showingEditor = false

    private var filteredNotes: [Note] {
        var result = notes

        if let tag = selectedTag {
            result = result.filter { $0.tags.contains { $0.id == tag.id } }
        }

        if !searchText.isEmpty {
            result = result.filter { $0.content.localizedCaseInsensitiveContains(searchText) }
        }

        return result
    }

    private var popularTags: [Tag] {
        tags.sorted { $0.notes.count > $1.notes.count }.prefix(10).map { $0 }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    if !popularTags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(popularTags, id: \.id) { tag in
                                    TagChip(
                                        tag: tag,
                                        isSelected: selectedTag?.id == tag.id
                                    ) {
                                        if selectedTag?.id == tag.id {
                                            selectedTag = nil
                                        } else {
                                            selectedTag = tag
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                        }
                        .background(Color(.systemBackground))
                    }

                    List {
                        ForEach(filteredNotes, id: \.id) { note in
                            NavigationLink(destination: NoteDetailView(note: note)) {
                                NoteCardView(note: note)
                            }
                        }
                        .onDelete(perform: deleteNotes)
                    }
                    .listStyle(.plain)
                }

                Button {
                    showingEditor = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.blue)
                        .clipShape(Circle())
                        .shadow(radius: 4)
                }
                .padding()
            }
            .navigationTitle("Notes")
            .searchable(text: $searchText, prompt: "Search notes")
            .sheet(isPresented: $showingEditor) {
                NoteEditorView()
            }
        }
    }

    private func deleteNotes(offsets: IndexSet) {
        for index in offsets {
            let note = filteredNotes[index]
            ImageStorageService.deleteImages(for: note.id)
            modelContext.delete(note)
        }
        cleanupOrphanedTags()
    }

    private func cleanupOrphanedTags() {
        for tag in tags where tag.notes.isEmpty {
            modelContext.delete(tag)
        }
    }
}

struct TagChip: View {
    let tag: Tag
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("#\(tag.name)")
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}
