import PhotosUI
import SwiftUI

struct CreateSandwichView: View {
    @EnvironmentObject var apiClient: APIClient
    @State private var title = ""
    @State private var description = ""
    @State private var ingredientText = ""
    @State private var ingredients: [String] = []
    @State private var locationName = ""
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var photoData: [Data] = []
    @State private var isSubmitting = false
    @State private var showSuccess = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Sandwich") {
                    TextField("Name your creation", text: $title)
                    TextField("Description (optional)", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Ingredients") {
                    HStack {
                        TextField("Add ingredient", text: $ingredientText)
                            .onSubmit { addIngredient() }
                        Button("Add") { addIngredient() }
                            .disabled(ingredientText.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    ForEach(ingredients, id: \.self) { ingredient in
                        Text(ingredient)
                    }
                    .onDelete { indices in
                        ingredients.remove(atOffsets: indices)
                    }
                }

                Section("Location") {
                    TextField("Where was it made?", text: $locationName)
                }

                Section("Photos") {
                    PhotosPicker(selection: $selectedPhotos, maxSelectionCount: 5, matching: .images) {
                        Label("Select Photos", systemImage: "photo.on.rectangle.angled")
                    }
                    if !photoData.isEmpty {
                        ScrollView(.horizontal) {
                            HStack {
                                ForEach(photoData.indices, id: \.self) { index in
                                    if let uiImage = UIImage(data: photoData[index]) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 80, height: 80)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                }
                            }
                        }
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }

                Section {
                    Button {
                        submit()
                    } label: {
                        if isSubmitting {
                            ProgressView()
                        } else {
                            Text("Share Sandwich")
                        }
                    }
                    .disabled(title.isEmpty || ingredients.isEmpty || isSubmitting)
                }
            }
            .navigationTitle("New Sandwich")
            .onChange(of: selectedPhotos) {
                loadPhotos()
            }
            .alert("Sandwich shared!", isPresented: $showSuccess) {
                Button("OK") { resetForm() }
            }
        }
    }

    private func addIngredient() {
        let trimmed = ingredientText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        ingredients.append(trimmed)
        ingredientText = ""
    }

    private func loadPhotos() {
        Task {
            var loaded: [Data] = []
            for item in selectedPhotos {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    loaded.append(data)
                }
            }
            photoData = loaded
        }
    }

    private func submit() {
        isSubmitting = true
        errorMessage = nil
        Task {
            do {
                _ = try await apiClient.createSandwich(
                    title: title,
                    description: description.isEmpty ? nil : description,
                    ingredients: ingredients,
                    locationName: locationName.isEmpty ? nil : locationName,
                    latitude: nil,
                    longitude: nil
                )
                // TODO: Upload photos after sandwich creation
                showSuccess = true
            } catch {
                errorMessage = error.localizedDescription
            }
            isSubmitting = false
        }
    }

    private func resetForm() {
        title = ""
        description = ""
        ingredientText = ""
        ingredients = []
        locationName = ""
        selectedPhotos = []
        photoData = []
    }
}
