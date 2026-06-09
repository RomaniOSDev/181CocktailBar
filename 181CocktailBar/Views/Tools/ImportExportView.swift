import SwiftUI
import UniformTypeIdentifiers

struct ImportExportView: View {
    @ObservedObject var viewModel: CocktailListViewModel
    @State private var showImporter = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                backupCard(
                    title: "Export Backup",
                    subtitle: "Save all cocktails and collections as JSON",
                    icon: "square.and.arrow.up.fill",
                    buttonTitle: "Export JSON",
                    isExport: true
                )

                backupCard(
                    title: "Import Backup",
                    subtitle: "Restore recipes from a backup file",
                    icon: "square.and.arrow.down.fill",
                    buttonTitle: "Import JSON",
                    isExport: false
                )
            }
            .padding(AppLayout.horizontalPadding)
            .padding(.bottom, 24)
        }
        .navigationTitle("Backup")
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
        .alert(
            viewModel.importIsError ? "Import Failed" : "Import Complete",
            isPresented: Binding(
                get: { viewModel.importMessage != nil },
                set: { if !$0 { viewModel.clearImportMessage() } }
            )
        ) {
            Button("OK") { viewModel.clearImportMessage() }
        } message: {
            Text(viewModel.importMessage ?? "")
        }
        .appBackground()
    }

    @ViewBuilder
    private func backupCard(
        title: String,
        subtitle: String,
        icon: String,
        buttonTitle: String,
        isExport: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .iconCircle(size: 48)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }

            if isExport, let data = viewModel.exportBackupData(), let url = writeTempFile(data: data) {
                ShareLink(item: url) {
                    Text(buttonTitle)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.background)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            } else if !isExport {
                Button { showImporter = true } label: {
                    Text(buttonTitle)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(AppTheme.accent.opacity(0.3), lineWidth: 1)
                        )
                }
            }
        }
        .padding(18)
        .cardStyle(elevation: .raised)
    }

    private func writeTempFile(data: Data) -> URL? {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("cocktail-backup-\(Int(Date().timeIntervalSince1970)).json")
        return (try? data.write(to: url)) != nil ? url : nil
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }
        if let data = try? Data(contentsOf: url) {
            viewModel.importBackupData(data)
        }
    }
}
