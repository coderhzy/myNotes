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
