import SwiftUI

struct WishListView: View {
    @EnvironmentObject private var model: StoreModel
    @Environment(\.dismiss) private var dismiss

    @State private var wishName: String = ""
    @State private var isSending: Bool = false
    @State private var errorMessage: String? = nil

    private var visibleWishes: [WishItem] {
        model.wishes.filter { $0.status != "rejected" }
    }

    private var canSubmit: Bool {
        !isSending && wishName.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
    }

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    Text(L("Missing an app? Wish for it, or vote for what others want. Popular wishes get added first."))
                        .font(.system(size: 14))
                        .foregroundColor(.inkSoft)
                        .lineSpacing(2)

                    wishFormCard

                    if visibleWishes.isEmpty {
                        Text(L("No wishes yet. Be the first."))
                            .font(.system(size: 14))
                            .foregroundColor(.inkSoft)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 36)
                    } else {
                        wishesListCard
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
            .background(Color.paper)
            .refreshable {
                await model.loadWishes()
            }
            .task {
                await model.loadWishes()
            }
            .navigationTitle(L("Wish list"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    SwiftUI.Button(L("Done")) {
                        dismiss()
                    }
                }
            }
        }
        .tint(.accent)
    }

    // MARK: - Form Card

    private var wishFormCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                TextField(L("App name"), text: $wishName)
                    .font(.system(size: 15))
                    .foregroundColor(.ink)
                    .autocorrectionDisabled(true)
                    .disabled(isSending)

                SwiftUI.Button {
                    submitWish()
                } label: {
                    Text(L("Wish"))
                        .font(.brand(14, .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .frame(height: 36)
                        .background(Color.brand)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(!canSubmit)
                .opacity(canSubmit ? 1.0 : 0.5)
            }

            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.system(size: 13))
                    .foregroundColor(.danger)
            }
        }
        .padding(14)
        .background(Color.paperRaised)
        .clipShape(RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous)
                .stroke(Color.paperSunk, lineWidth: 1)
        )
    }

    // MARK: - Wishes List

    private var wishesListCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(visibleWishes.enumerated()), id: \.element.id) { index, item in
                wishRow(item)

                if index < visibleWishes.count - 1 {
                    Rectangle()
                        .fill(Color.paperSunk)
                        .frame(height: 1)
                        .padding(.horizontal, 16)
                }
            }
        }
        .background(Color.paperRaised)
        .clipShape(RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous)
                .stroke(Color.paperSunk, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func wishRow(_ item: WishItem) -> some View {
        if item.status == "added" {
            let matchingBundleId = item.bundleId.flatMap { bid in
                model.apps.contains(where: { $0.id == bid }) ? bid : nil
            }
            if let bundleId = matchingBundleId {
                SwiftUI.Button {
                    Haptics.selection()
                    model.openAppID = bundleId
                    dismiss()
                } label: {
                    addedRowContent(name: item.name)
                }
                .buttonStyle(.plain)
            } else {
                addedRowContent(name: item.name)
            }
        } else {
            let isVoted = model.votedWishes.contains(item.id)
            HStack(spacing: 12) {
                Text(item.name)
                    .font(.brand(16, .semibold))
                    .foregroundColor(.ink)
                    .lineLimit(1)

                Spacer(minLength: 8)

                SwiftUI.Button {
                    guard !isVoted else { return }
                    Haptics.selection()
                    Task {
                        await model.vote(item)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 12, weight: .bold))
                        Text("\(item.votes)")
                            .font(.brand(14, .semibold))
                    }
                    .foregroundColor(isVoted ? Color.paper : Color.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(isVoted ? Color.accent : Color.paperSunk)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(16)
        }
    }

    private func addedRowContent(name: String) -> some View {
        HStack(spacing: 12) {
            Text(name)
                .font(.brand(16, .semibold))
                .foregroundColor(.ink)
                .lineLimit(1)

            Spacer(minLength: 8)

            Text(L("Added"))
                .font(.brand(12, .semibold))
                .foregroundColor(.success)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.success.opacity(0.14))
                .clipShape(Capsule())
        }
        .padding(16)
        .contentShape(Rectangle())
    }

    // MARK: - Actions

    private func submitWish() {
        guard canSubmit else { return }
        let nameToSend = wishName
        isSending = true
        errorMessage = nil

        Task {
            let err = await model.addWish(nameToSend)
            isSending = false
            if let err = err {
                errorMessage = err
                Haptics.notify(.error)
            } else {
                wishName = ""
                Haptics.notify(.success)
            }
        }
    }
}
