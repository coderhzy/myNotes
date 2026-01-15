//
//  NoteDetailView.swift
//  myNotes
//

import SwiftUI
import SwiftData

struct NoteDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var allTags: [Tag]

    let note: Note

    @State private var showingEditor = false
    @State private var showingDeleteAlert = false
    @State private var selectedImageIndex: Int?

    private var images: [UIImage] {
        note.imagePaths.compactMap { ImageStorageService.loadImage(from: $0) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(note.content)
                    .font(.body)

                if !images.isEmpty {
                    ImageGrid(images: images) { index in
                        selectedImageIndex = index
                    }
                }

                if !note.tags.isEmpty {
                    FlowLayout(spacing: 8) {
                        ForEach(note.tags, id: \.id) { tag in
                            NavigationLink(destination: TagDetailView(tag: tag)) {
                                Text("#\(tag.name)")
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundStyle(.blue)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                HStack {
                    Text("Created: \(note.createdAt, format: .dateTime)")
                    Spacer()
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if note.updatedAt != note.createdAt {
                    Text("Updated: \(note.updatedAt, format: .dateTime)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        showingEditor = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }

                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingEditor) {
            NoteEditorView(existingNote: note)
        }
        .fullScreenCover(item: $selectedImageIndex) { index in
            ImageGalleryView(images: images, initialIndex: index)
        }
        .alert("Delete Note?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                deleteNote()
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }

    private func deleteNote() {
        ImageStorageService.deleteImages(for: note.id)
        modelContext.delete(note)

        // Cleanup orphaned tags
        for tag in allTags where tag.notes.isEmpty {
            modelContext.delete(tag)
        }

        dismiss()
    }
}

extension Int: @retroactive Identifiable {
    public var id: Int { self }
}

struct ImageGrid: View {
    let images: [UIImage]
    let onTap: (Int) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 8) {
            ForEach(images.indices, id: \.self) { index in
                Image(uiImage: images[index])
                    .resizable()
                    .scaledToFill()
                    .frame(minHeight: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .onTapGesture {
                        onTap(index)
                    }
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, frame) in result.frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, frames: [CGRect]) {
        let maxWidth = proposal.width ?? .infinity
        var frames: [CGRect] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)

            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }

            frames.append(CGRect(x: x, y: y, width: size.width, height: size.height))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), frames)
    }
}
