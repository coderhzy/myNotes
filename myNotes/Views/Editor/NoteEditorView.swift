//
//  NoteEditorView.swift
//  myNotes
//

import SwiftUI
import SwiftData
import PhotosUI

struct NoteEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var existingNote: Note?

    @State private var content: String = ""
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedImages: [UIImage] = []
    @State private var existingImagePaths: [String] = []
    @State private var isSaving = false

    private var isEditing: Bool { existingNote != nil }
    private var canSave: Bool { !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var totalImageCount: Int { existingImagePaths.count + selectedImages.count }
    private var canAddMoreImages: Bool { totalImageCount < 4 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    TextField("What's happening?", text: $content, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(5...10)
                        .padding()
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    if !existingImagePaths.isEmpty || !selectedImages.isEmpty {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
                            ForEach(existingImagePaths, id: \.self) { path in
                                if let image = ImageStorageService.loadImage(from: path) {
                                    ImageThumbnail(image: image) {
                                        existingImagePaths.removeAll { $0 == path }
                                    }
                                }
                            }

                            ForEach(selectedImages.indices, id: \.self) { index in
                                ImageThumbnail(image: selectedImages[index]) {
                                    selectedImages.remove(at: index)
                                }
                            }
                        }
                    }

                    if canAddMoreImages {
                        PhotosPicker(
                            selection: $selectedItems,
                            maxSelectionCount: 4 - totalImageCount,
                            matching: .images
                        ) {
                            Label("Add Photos (\(totalImageCount)/4)", systemImage: "photo.on.rectangle.angled")
                        }
                        .onChange(of: selectedItems) { _, newItems in
                            Task {
                                for item in newItems {
                                    if let data = try? await item.loadTransferable(type: Data.self),
                                       let image = UIImage(data: data) {
                                        selectedImages.append(image)
                                    }
                                }
                                selectedItems.removeAll()
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(isEditing ? "Edit Note" : "New Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Save" : "Post") {
                        saveNote()
                    }
                    .disabled(!canSave || isSaving)
                }
            }
            .onAppear {
                if let note = existingNote {
                    content = note.content
                    existingImagePaths = note.imagePaths
                }
            }
        }
    }

    private func saveNote() {
        isSaving = true

        let note: Note
        if let existing = existingNote {
            note = existing
            note.content = content
            note.updatedAt = Date()

            // Delete removed images
            let removedPaths = existing.imagePaths.filter { !existingImagePaths.contains($0) }
            for path in removedPaths {
                ImageStorageService.deleteImage(at: path)
            }
            note.imagePaths = existingImagePaths
        } else {
            note = Note(content: content)
            modelContext.insert(note)
        }

        // Save new images
        for image in selectedImages {
            if let path = ImageStorageService.saveImage(image, for: note.id) {
                note.imagePaths.append(path)
            }
        }

        // Update tags
        updateTags(for: note)

        dismiss()
    }

    @Query private var allTags: [Tag]

    private func updateTags(for note: Note) {
        let tagNames = TagParser.parse(content)

        // Clear existing tags
        note.tags.removeAll()

        // Add/create tags
        for tagName in tagNames {
            if let existingTag = allTags.first(where: { $0.name == tagName }) {
                note.tags.append(existingTag)
            } else {
                let newTag = Tag(name: tagName)
                modelContext.insert(newTag)
                note.tags.append(newTag)
            }
        }
    }
}

struct ImageThumbnail: View {
    let image: UIImage
    let onDelete: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.white, .black.opacity(0.6))
            }
            .padding(4)
        }
    }
}
