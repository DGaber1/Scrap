import PhotosUI
import SwiftUI
import ScrapCore

/// Scan a grocery receipt, check what was read, and add it to the kitchen.
/// Opened from the "+" button in the tab bar.
struct ScpReceiptUploadView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ScpReceiptUploadViewModel
    @State private var showsCamera = false
    @State private var pickedPhoto: PhotosPickerItem?
    private let kitchen: ScpKitchenViewModel

    init(dependencies: ScpAppDependencies, kitchen: ScpKitchenViewModel) {
        self.kitchen = kitchen
        _viewModel = State(
            initialValue: ScpReceiptUploadViewModel(
                recognizer: dependencies.receiptRecognizer,
                ingredientRepository: dependencies.ingredientRepository
            )
        )
    }

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(ScpColor.background)
                .navigationTitle("Scan a receipt")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
        .fullScreenCover(isPresented: $showsCamera) {
            ScpDocumentCameraView { pages in
                showsCamera = false
                Task { await viewModel.scan(pages: pages) }
            }
            .ignoresSafeArea()
        }
        .onChange(of: pickedPhoto) { _, photo in
            guard let photo else { return }
            Task {
                if let data = try? await photo.loadTransferable(type: Data.self) {
                    await viewModel.scan(pages: [data])
                }
                pickedPhoto = nil
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            captureOptions(message: "Take a photo of your grocery receipt and Scrap will add the food to your kitchen.")
        case .loading:
            ProgressView("Reading your receipt…")
        case .empty:
            captureOptions(message: "We couldn't find any items. Try again with the whole receipt in the photo and good light.")
        case .failed(let error):
            captureOptions(message: LocalizedStringKey(error.userMessage))
        case .loaded:
            reviewList
        }
    }

    private func captureOptions(message: LocalizedStringKey) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.viewfinder")
                .font(.system(size: 48))
                .foregroundStyle(ScpColor.brand)
            Text(message)
                .font(.callout)
                .foregroundStyle(ScpColor.textMuted)
                .multilineTextAlignment(.center)
            if ScpDocumentCameraView.isSupported {
                Button("Scan with camera") { showsCamera = true }
                    .buttonStyle(ScpPrimaryButtonStyle())
            }
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                Text("Choose a photo")
            }
            .buttonStyle(ScpSoftButtonStyle())
        }
        .padding(32)
    }

    private var reviewList: some View {
        VStack(spacing: 0) {
            List {
                Section {
                    ForEach($viewModel.reviewItems) { $item in
                        HStack(spacing: 12) {
                            Toggle("Include", isOn: $item.isIncluded)
                                .labelsHidden()
                                .tint(ScpColor.brand)
                            TextField("Item", text: $item.name)
                            if let price = item.price {
                                Text(price, format: .currency(code: "USD"))
                                    .font(.footnote)
                                    .foregroundStyle(ScpColor.textMuted)
                            }
                        }
                        .listRowBackground(ScpColor.card)
                    }
                } header: {
                    Text("Check what we found. Fix any names, or untick items that aren't food.")
                        .textCase(nil)
                }
            }
            .scrollContentBackground(.hidden)

            Button("Add \(viewModel.includedCount) items to my kitchen") {
                Task {
                    await viewModel.addIncludedItems(to: kitchen)
                    dismiss()
                }
            }
            .buttonStyle(ScpPrimaryButtonStyle())
            .disabled(viewModel.includedCount == 0)
            .padding()
        }
    }
}

#Preview {
    ScpReceiptUploadView(dependencies: .preview(), kitchen: ScpKitchenViewModel(repository: InMemoryScpKitchenRepository()))
}
