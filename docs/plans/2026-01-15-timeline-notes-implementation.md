# Timeline Notes Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a Twitter-like personal notes app with image support, tags, and search functionality.

**Architecture:** SwiftUI views backed by SwiftData models. Images stored in app sandbox with paths in database. Tags parsed from note content using regex.

**Tech Stack:** SwiftUI, SwiftData, PhotosPicker, Swift Testing

---

## Task 1: Create Tag Model

**Files:**
- Create: `myNotes/Models/Tag.swift`

**Step 1: Create the Tag model**

```swift
//
//  Tag.swift
//  myNotes
//

import Foundation
import SwiftData

@Model
final class Tag {
    var id: UUID
    var name: String
    @Relationship(inverse: \Note.tags) var notes: [Note]

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.notes = []
    }
}
```

**Step 2: Create Models directory and file**

Run: `mkdir -p myNotes/Models && touch myNotes/Models/Tag.swift`

**Step 3: Commit**

```bash
git add myNotes/Models/Tag.swift
git commit -m "feat: add Tag model"
```

---

## Task 2: Create Note Model

**Files:**
- Create: `myNotes/Models/Note.swift`
- Delete: `myNotes/Item.swift`

**Step 1: Create the Note model**

```swift
//
//  Note.swift
//  myNotes
//

import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var content: String
    var imagePaths: [String]
    var createdAt: Date
    var updatedAt: Date
    var tags: [Tag]

    init(content: String, imagePaths: [String] = []) {
        self.id = UUID()
        self.content = content
        self.imagePaths = imagePaths
        self.createdAt = Date()
        self.updatedAt = Date()
        self.tags = []
    }
}
```

**Step 2: Delete old Item.swift**

Run: `rm myNotes/Item.swift`

**Step 3: Commit**

```bash
git add myNotes/Models/Note.swift
git add -u myNotes/Item.swift
git commit -m "feat: add Note model, remove Item"
```

---

## Task 3: Create TagParser Utility

**Files:**
- Create: `myNotes/Utilities/TagParser.swift`
- Create: `myNotesTests/TagParserTests.swift`

**Step 1: Write failing test**

```swift
//
//  TagParserTests.swift
//  myNotesTests
//

import Testing
@testable import myNotes

struct TagParserTests {

    @Test func parsesSingleTag() {
        let content = "Hello #world"
        let tags = TagParser.parse(content)
        #expect(tags == ["world"])
    }

    @Test func parsesMultipleTags() {
        let content = "Hello #world #swift #ios"
        let tags = TagParser.parse(content)
        #expect(tags == ["world", "swift", "ios"])
    }

    @Test func parsesChineseTags() {
        let content = "今天 #学习 了 #Swift编程"
        let tags = TagParser.parse(content)
        #expect(tags == ["学习", "Swift编程"])
    }

    @Test func returnsEmptyForNoTags() {
        let content = "Hello world without tags"
        let tags = TagParser.parse(content)
        #expect(tags.isEmpty)
    }

    @Test func ignoresDuplicateTags() {
        let content = "#hello #world #hello"
        let tags = TagParser.parse(content)
        #expect(tags == ["hello", "world"])
    }
}
```

**Step 2: Run test to verify it fails**

Run: `xcodebuild test -scheme myNotes -destination 'platform=iOS Simulator,name=iPhone 16'`
Expected: FAIL - TagParser not found

**Step 3: Write implementation**

```swift
//
//  TagParser.swift
//  myNotes
//

import Foundation

enum TagParser {
    private static let pattern = #"#([\u4e00-\u9fa5\w]+)"#

    static func parse(_ content: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return []
        }

        let range = NSRange(content.startIndex..., in: content)
        let matches = regex.matches(in: content, range: range)

        var seen = Set<String>()
        var result: [String] = []

        for match in matches {
            if let tagRange = Range(match.range(at: 1), in: content) {
                let tag = String(content[tagRange])
                if !seen.contains(tag) {
                    seen.insert(tag)
                    result.append(tag)
                }
            }
        }

        return result
    }
}
```

**Step 4: Create directories and files**

Run: `mkdir -p myNotes/Utilities`

**Step 5: Run tests to verify they pass**

Run: `xcodebuild test -scheme myNotes -destination 'platform=iOS Simulator,name=iPhone 16'`
Expected: PASS

**Step 6: Commit**

```bash
git add myNotes/Utilities/TagParser.swift myNotesTests/TagParserTests.swift
git commit -m "feat: add TagParser with tests"
```

---

## Task 4: Create ImageStorageService

**Files:**
- Create: `myNotes/Services/ImageStorageService.swift`

**Step 1: Write the service**

```swift
//
//  ImageStorageService.swift
//  myNotes
//

import Foundation
import UIKit

enum ImageStorageService {
    private static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private static func imageDirectory(for noteId: UUID) -> URL {
        documentsDirectory.appendingPathComponent("NoteImages/\(noteId.uuidString)")
    }

    static func saveImage(_ image: UIImage, for noteId: UUID) -> String? {
        let directory = imageDirectory(for: noteId)

        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            return nil
        }

        guard let data = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }

        let filename = "\(UUID().uuidString).jpg"
        let fileURL = directory.appendingPathComponent(filename)

        do {
            try data.write(to: fileURL)
            return "NoteImages/\(noteId.uuidString)/\(filename)"
        } catch {
            return nil
        }
    }

    static func loadImage(from path: String) -> UIImage? {
        let fileURL = documentsDirectory.appendingPathComponent(path)
        guard let data = try? Data(contentsOf: fileURL) else {
            return nil
        }
        return UIImage(data: data)
    }

    static func deleteImages(for noteId: UUID) {
        let directory = imageDirectory(for: noteId)
        try? FileManager.default.removeItem(at: directory)
    }

    static func deleteImage(at path: String) {
        let fileURL = documentsDirectory.appendingPathComponent(path)
        try? FileManager.default.removeItem(at: fileURL)
    }
}
```

**Step 2: Create directory**

Run: `mkdir -p myNotes/Services`

**Step 3: Commit**

```bash
git add myNotes/Services/ImageStorageService.swift
git commit -m "feat: add ImageStorageService"
```

---

## Task 5: Update App Entry Point

**Files:**
- Modify: `myNotes/myNotesApp.swift`

**Step 1: Update ModelContainer schema**

```swift
//
//  myNotesApp.swift
//  myNotes
//

import SwiftUI
import SwiftData

@main
struct myNotesApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Note.self,
            Tag.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            TimelineView()
        }
        .modelContainer(sharedModelContainer)
    }
}
```

**Step 2: Commit**

```bash
git add myNotes/myNotesApp.swift
git commit -m "feat: update app entry point with new models"
```

---

## Task 6: Create NoteCardView

**Files:**
- Create: `myNotes/Views/Timeline/NoteCardView.swift`

**Step 1: Write the view**

```swift
//
//  NoteCardView.swift
//  myNotes
//

import SwiftUI

struct NoteCardView: View {
    let note: Note

    private var displayContent: String {
        if note.content.count > 100 {
            return String(note.content.prefix(100)) + "..."
        }
        return note.content
    }

    private var firstImage: UIImage? {
        guard let firstPath = note.imagePaths.first else { return nil }
        return ImageStorageService.loadImage(from: firstPath)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(displayContent)
                .font(.body)
                .lineLimit(4)

            if let image = firstImage {
                HStack {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    if note.imagePaths.count > 1 {
                        Text("+\(note.imagePaths.count - 1)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if !note.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(note.tags, id: \.id) { tag in
                            Text("#\(tag.name)")
                                .font(.caption)
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }

            Text(note.createdAt, style: .relative)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
```

**Step 2: Create directory**

Run: `mkdir -p myNotes/Views/Timeline`

**Step 3: Commit**

```bash
git add myNotes/Views/Timeline/NoteCardView.swift
git commit -m "feat: add NoteCardView"
```

---

## Task 7: Create TimelineView

**Files:**
- Create: `myNotes/Views/Timeline/TimelineView.swift`
- Delete: `myNotes/ContentView.swift`

**Step 1: Write the view**

```swift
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
```

**Step 2: Delete old ContentView.swift**

Run: `rm myNotes/ContentView.swift`

**Step 3: Commit**

```bash
git add myNotes/Views/Timeline/TimelineView.swift
git add -u myNotes/ContentView.swift
git commit -m "feat: add TimelineView, remove ContentView"
```

---

## Task 8: Create NoteEditorView

**Files:**
- Create: `myNotes/Views/Editor/NoteEditorView.swift`

**Step 1: Write the view**

```swift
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
```

**Step 2: Create directory**

Run: `mkdir -p myNotes/Views/Editor`

**Step 3: Commit**

```bash
git add myNotes/Views/Editor/NoteEditorView.swift
git commit -m "feat: add NoteEditorView with photo picker"
```

---

## Task 9: Create NoteDetailView

**Files:**
- Create: `myNotes/Views/Detail/NoteDetailView.swift`

**Step 1: Write the view**

```swift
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
```

**Step 2: Create directory**

Run: `mkdir -p myNotes/Views/Detail`

**Step 3: Commit**

```bash
git add myNotes/Views/Detail/NoteDetailView.swift
git commit -m "feat: add NoteDetailView with image grid"
```

---

## Task 10: Create ImageGalleryView

**Files:**
- Create: `myNotes/Views/Detail/ImageGalleryView.swift`

**Step 1: Write the view**

```swift
//
//  ImageGalleryView.swift
//  myNotes
//

import SwiftUI

struct ImageGalleryView: View {
    @Environment(\.dismiss) private var dismiss

    let images: [UIImage]
    let initialIndex: Int

    @State private var currentIndex: Int = 0
    @State private var scale: CGFloat = 1.0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            TabView(selection: $currentIndex) {
                ForEach(images.indices, id: \.self) { index in
                    Image(uiImage: images[index])
                        .resizable()
                        .scaledToFit()
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .automatic))

            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundStyle(.white)
                            .padding()
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .padding()
                }
                Spacer()

                if images.count > 1 {
                    Text("\(currentIndex + 1) / \(images.count)")
                        .foregroundStyle(.white)
                        .padding(.bottom)
                }
            }
        }
        .onAppear {
            currentIndex = initialIndex
        }
    }
}
```

**Step 2: Commit**

```bash
git add myNotes/Views/Detail/ImageGalleryView.swift
git commit -m "feat: add ImageGalleryView for fullscreen photos"
```

---

## Task 11: Create TagDetailView

**Files:**
- Create: `myNotes/Views/Tag/TagDetailView.swift`

**Step 1: Write the view**

```swift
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
```

**Step 2: Create directory**

Run: `mkdir -p myNotes/Views/Tag`

**Step 3: Commit**

```bash
git add myNotes/Views/Tag/TagDetailView.swift
git commit -m "feat: add TagDetailView"
```

---

## Task 12: Update Xcode Project

**Files:**
- Modify: `myNotes.xcodeproj/project.pbxproj`

**Step 1: Open Xcode and verify build**

Run: `open myNotes.xcodeproj`

Note: After opening Xcode, it will automatically detect the new files. Build the project (Cmd+B) to verify everything compiles correctly.

**Step 2: Final commit**

```bash
git add -A
git commit -m "chore: final project structure update"
```

---

## Summary

| Task | Component | Description |
|------|-----------|-------------|
| 1 | Tag Model | SwiftData model for tags |
| 2 | Note Model | SwiftData model for notes |
| 3 | TagParser | Parse #tags from content |
| 4 | ImageStorageService | Save/load images from sandbox |
| 5 | App Entry | Update ModelContainer |
| 6 | NoteCardView | Timeline card component |
| 7 | TimelineView | Main timeline with search/filter |
| 8 | NoteEditorView | Create/edit notes with photos |
| 9 | NoteDetailView | Full note view |
| 10 | ImageGalleryView | Fullscreen photo viewer |
| 11 | TagDetailView | Notes filtered by tag |
| 12 | Xcode Project | Verify build |
