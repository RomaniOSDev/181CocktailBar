import SwiftUI

struct RecipeTemplatesView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: CocktailListViewModel
    @State private var selectedTemplate: RecipeTemplate?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Start from a classic recipe and customize it to your taste.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .padding(.horizontal, AppLayout.horizontalPadding)

                LazyVStack(spacing: AppLayout.cellSpacing) {
                    ForEach(RecipeTemplateService.templates) { template in
                        Button { selectedTemplate = template } label: {
                            TemplateListCell(template: template)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, AppLayout.horizontalPadding)
            }
            .padding(.bottom, 24)
        }
        .appBackground()
        .navigationTitle("Templates")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
                    .foregroundStyle(AppTheme.danger)
            }
        }
        .sheet(item: $selectedTemplate) { template in
            NavigationStack {
                CocktailFormView(template: template) { cocktail in
                    viewModel.upsertCocktail(cocktail)
                    dismiss()
                }
            }
        }
    }
}

extension RecipeTemplate: Hashable {
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: RecipeTemplate, rhs: RecipeTemplate) -> Bool { lhs.id == rhs.id }
}
