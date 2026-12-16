import SwiftUI

// MARK: - SourcesView

struct SourcesView: View {
    @EnvironmentObject private var model: StoreModel
    @State private var isAddSheetPresented = false
    @State private var sourceToRemove: SpSourceItem? = nil
    @State private var isConfirmRemovePresented = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                headerSection

                if model.sources.isEmpty {
                    emptySourcesView
                } else {
                    sourcesListSection
                    addSourceButton
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 140)
        }
        .background(Color.paper)
        .sheet(isPresented: $isAddSheetPresented) {
            AddSourceSheet()
                .environmentObject(model)
                .presentationDetents([.medium])
        }
        .confirmationDialog(
            L("Remove source?"),
            isPresented: $isConfirmRemovePresented,
            titleVisibility: .visible
        ) {
            Button(L("Remove"), role: .destructive) {
                if let source = sourceToRemove {
                    model.removeSource(source)
                }
            }
            Button(L("Cancel"), role: .cancel) {}
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(L("Sources"))
                .font(.brand(34, .extrabold))
                .foregroundColor(.ink)
        }
        .padding(.horizontal, 20)
    }

    private var emptySourcesView: some View {
        VStack(spacing: 16) {
            Spacer()
                .frame(height: 32)

            Mark3DTile(size: 96)

            Text(L("No sources"))
                .font(.brand(22, .extrabold))
                .foregroundColor(.ink)

            Text(L("Add a source to see apps here."))
                .font(.system(size: 14))
                .foregroundColor(.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)

            Button {
                Haptics.impact(.medium)
                isAddSheetPresented = true
            } label: {
                Text(L("Add source"))
                    .font(.brand(15, .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .frame(height: 48)
                    .background(Color.brand)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
    }

    private var sourcesListSection: some View {
        VStack(spacing: 12) {
            ForEach(model.sources) { source in
                sourceCard(source: source)
            }
        }
        .padding(.horizontal, 20)
    }

    private func sourceCard(source: SpSourceItem) -> some View {
        HStack(spacing: 14) {
            ZStack {
                source.tint
                Text(String(source.name.prefix(1)).uppercased())
                    .font(.brand(20, .extrabold))
                    .foregroundColor(.white)
            }
            .frame(width: 44, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.paperSunk, lineWidth: 1.5)
            )

            VStack(alignment: .leading, spacing: 3) {
                Text(source.name)
                    .font(.brand(17, .semibold))
                    .foregroundColor(.ink)

                Text(source.url)
                    .font(.system(size: 12))
                    .foregroundColor(.inkFaint)
                    .lineLimit(1)
            }

            Spacer()

            Text(source.appCount == 1 ? L("1 app") : L("%d apps", source.appCount))
                .font(.brand(12, .semibold))
                .foregroundColor(.inkSoft)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.paperSunk)
                .clipShape(Capsule())

            Menu {
                Button(role: .destructive) {
                    sourceToRemove = source
                    isConfirmRemovePresented = true
                } label: {
                    Label(L("Remove"), systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.inkSoft)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .accessibilityLabel(L("Actions for %@", source.name))
        }
        .padding(16)
        .background(Color.paperRaised)
        .clipShape(RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous)
                .stroke(Color.paperSunk, lineWidth: 1)
        )
    }

    private var addSourceButton: some View {
        Button {
            Haptics.impact(.medium)
            isAddSheetPresented = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                Text(L("Add source"))
                    .font(.brand(16, .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.brand)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
    }
}

// MARK: - AddSourceSheet

struct AddSourceSheet: View {
    @EnvironmentObject private var model: StoreModel
    @Environment(\.dismiss) private var dismiss

    @State private var urlString: String = ""
    @State private var errorMessage: String? = nil
    @State private var isLoading: Bool = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text(L("Enter the address of a compatible source."))
                    .font(.system(size: 14))
                    .foregroundColor(.inkSoft)

                VStack(alignment: .leading, spacing: 8) {
                    TextField("https://example.com/source.json", text: $urlString)
                        .font(.system(size: 15))
                        .foregroundColor(.ink)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(Color.paperSunk)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(errorMessage != nil ? Color.danger : Color.paperSunk, lineWidth: 1)
                        )

                    if let errorMessage = errorMessage {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.circle.fill")
                                .font(.system(size: 13))
                            Text(errorMessage)
                                .font(.system(size: 13, weight: .medium))
                        }
                        .foregroundColor(.danger)
                        .padding(.horizontal, 4)
                    }
                }

                Spacer()

                Button {
                    addSource()
                } label: {
                    HStack {
                        Spacer()
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .padding(.trailing, 6)
                        }
                        Text(L("Add"))
                            .font(.brand(16, .semibold))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .frame(height: 48)
                    .background(Color.brand)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(isLoading || urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.6 : 1.0)
            }
            .padding(20)
            .background(Color.paper)
            .navigationTitle(L("Add source"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("Cancel")) {
                        dismiss()
                    }
                    .foregroundColor(.brand)
                }
            }
        }
    }

    private func addSource() {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                try await model.addSource(urlString)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
}
