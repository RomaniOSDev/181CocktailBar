import SwiftUI
import PhotosUI

struct CocktailFormView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: CocktailFormViewModel
    let onSave: (CocktailModel) -> Void

    init(cocktail: CocktailModel? = nil, template: RecipeTemplate? = nil, onSave: @escaping (CocktailModel) -> Void) {
        _viewModel = StateObject(wrappedValue: CocktailFormViewModel(cocktail: cocktail, template: template))
        self.onSave = onSave
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                FormSectionCard(title: "Name") {
                    TextField("Cocktail name", text: $viewModel.name)
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(12)
                        .depthInset()
                }

                FormSectionCard(title: "Strength") {
                    Picker("Strength", selection: $viewModel.strength) {
                        ForEach(Strength.allCases) { s in
                            Text(s.displayName).tag(s)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                FormSectionCard(title: "Rating") {
                    StarRatingView(rating: viewModel.rating, isInteractive: true) { viewModel.rating = $0 }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }

                FormSectionCard(title: "Tags") {
                    TagPickerView(selectedTags: $viewModel.tags)
                }

                FormSectionCard(title: "Ingredients", footer: "One ingredient per line") {
                    TextEditor(text: $viewModel.ingredients)
                        .frame(minHeight: 110)
                        .foregroundStyle(AppTheme.textPrimary)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .depthInset()
                }

                FormSectionCard(title: "Instruction Steps", footer: "Optional timer in seconds per step") {
                    InstructionStepsEditor(steps: $viewModel.instructionSteps)
                }

                FormSectionCard(title: "My Notes") {
                    TextEditor(text: $viewModel.notes)
                        .frame(minHeight: 90)
                        .foregroundStyle(AppTheme.textPrimary)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .depthInset()
                }

                FormSectionCard(title: "Photo") {
                    VStack(spacing: 12) {
                        PhotosPicker(selection: $viewModel.selectedPhotoItem, matching: .images, photoLibrary: .shared()) {
                            HStack {
                                Label("Choose Photo", systemImage: "photo.on.rectangle.angled")
                                    .foregroundStyle(AppTheme.accent)
                                Spacer()
                                if viewModel.imageData != nil {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(AppTheme.accent)
                                }
                            }
                            .padding(12)
                            .depthInset()
                        }

                        if let data = viewModel.imageData, let img = UIImage(data: data) {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 180)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }

                FormSectionCard(title: "Favorites") {
                    Toggle("Add to Favorites", isOn: $viewModel.isLiked)
                        .tint(AppTheme.accent)
                }

                if let message = viewModel.validationMessage {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.danger)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                }
            }
            .padding(AppLayout.horizontalPadding)
            .padding(.bottom, 24)
        }
        .appBackground()
        .navigationTitle(viewModel.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
                    .foregroundStyle(AppTheme.danger)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    if let cocktail = viewModel.buildCocktail() {
                        onSave(cocktail)
                        dismiss()
                    }
                }
                .fontWeight(.bold)
                .foregroundStyle(AppTheme.accent)
                .disabled(!viewModel.isValid)
            }
        }
        .onChange(of: viewModel.selectedPhotoItem) { _ in
            Task { await viewModel.loadSelectedPhoto() }
        }
    }
}
