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
