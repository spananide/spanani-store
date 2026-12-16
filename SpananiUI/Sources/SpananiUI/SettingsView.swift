import SwiftUI

// MARK: - SettingsView

struct SettingsView: View {
    @EnvironmentObject private var model: StoreModel
    @State private var isConfirmSignOutPresented = false
    @State private var showLogs = UserDefaults.standard.bool(forKey: "logs")

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                accountSection
                refreshingSection
                connectionSection
                aboutSection
            }
            .padding(.top, 16)
            .padding(.bottom, 140)
        }
        .background(Color.paper)
        .confirmationDialog(
            L("Sign out of Apple ID?"),
            isPresented: $isConfirmSignOutPresented,
            titleVisibility: .visible
        ) {
            Button(L("Sign out"), role: .destructive) {
                model.signOut()
            }
            Button(L("Cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $showLogs) {
            LogsView()
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(L("Settings"))
                .font(.brand(34, .extrabold))
                .foregroundColor(.ink)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Account Section

    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Apple ID")
                .font(.brand(16, .semibold))
                .foregroundColor(.inkSoft)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Apple ID")
                            .font(.system(size: 13))
                            .foregroundColor(.inkFaint)

                        Text(model.account.appleID ?? L("Not signed in"))
                            .font(.brand(16, .semibold))
                            .foregroundColor(.ink)
                    }

                    Spacer()

                    statusPill(
                        text: model.account.appleID != nil ? L("Signed in") : L("Not signed in"),
                        color: model.account.appleID != nil ? .success : .warning
                    )
                }
                .padding(16)

                if model.account.appleID != nil {
                    Rectangle()
                        .fill(Color.paperSunk)
                        .frame(height: 1)
                        .padding(.horizontal, 16)

                    Button {
                        isConfirmSignOutPresented = true
                    } label: {
                        HStack {
                            Text(L("Sign out"))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.danger)
                            Spacer()
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.danger)
                        }
                        .padding(16)
                    }
                    .buttonStyle(.plain)
                } else {
                    Rectangle()
                        .fill(Color.paperSunk)
                        .frame(height: 1)
                        .padding(.horizontal, 16)

                    Button {
                        model.signIn()
                    } label: {
                        HStack {
                            Text(L("Sign in"))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.brand)
                            Spacer()
                            Image(systemName: "person.crop.circle.badge.checkmark")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.brand)
                        }
                        .padding(16)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(Color.paperRaised)
            .clipShape(RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous)
                    .stroke(Color.paperSunk, lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Refreshing Section

    private var refreshingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("Refreshing"))
                .font(.brand(16, .semibold))
                .foregroundColor(.inkSoft)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    Toggle(isOn: Binding(
                        get: { model.autoRefreshEnabled },
                        set: { model.setAutoRefresh($0) }
                    )) {
                        Text(L("Refresh automatically"))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.ink)
                    }
                    .tint(.brand)

                    Text(L("Refreshes apps in the background before they expire. iOS decides when it runs, so open the store now and then."))
                        .font(.system(size: 13))
                        .foregroundColor(.inkSoft)
                }
                .padding(16)

                Rectangle()
                    .fill(Color.paperSunk)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 8) {
                    Toggle(isOn: Binding(
                        get: { model.remindersEnabled },
                        set: { model.setReminders($0) }
                    )) {
                        Text(L("Expiry reminders"))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.ink)
                    }
                    .tint(.brand)

                    Text(L("A notification 24 hours before an app expires."))
                        .font(.system(size: 13))
                        .foregroundColor(.inkSoft)
                }
                .padding(16)
            }
            .background(Color.paperRaised)
            .clipShape(RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous)
                    .stroke(Color.paperSunk, lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Connection Section

    private var connectionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("Connection"))
                .font(.brand(16, .semibold))
                .foregroundColor(.inkSoft)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                HStack {
                    Text(L("Pairing file"))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.ink)

                    Spacer()

                    Text(model.account.isPaired ? L("Loaded") : L("Missing"))
                        .font(.brand(14, .semibold))
                        .foregroundColor(model.account.isPaired ? .success : .danger)
                }
                .padding(16)

                Rectangle()
                    .fill(Color.paperSunk)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                HStack {
                    Text(L("VPN loopback"))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.ink)

                    Spacer()

                    Text(model.account.vpnOn ? L("Active") : L("Inactive"))
                        .font(.brand(14, .semibold))
                        .foregroundColor(model.account.vpnOn ? .success : .warning)
                }
                .padding(16)

                Rectangle()
                    .fill(Color.paperSunk)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                HStack {
                    Text(L("Widgets"))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.ink)

                    Spacer()

                    Text(model.account.widgetsReady ? L("Ready") : L("Needs app group"))
                        .font(.brand(14, .semibold))
                        .foregroundColor(model.account.widgetsReady ? .success : .warning)
                }
                .padding(16)

                Rectangle()
                    .fill(Color.paperSunk)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                Button {
                    model.openAnisetteSettings()
                } label: {
                    HStack {
                        Text(L("Anisette server"))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.ink)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.inkFaint)
                    }
                    .padding(16)
                }
                .buttonStyle(.plain)
            }
            .background(Color.paperRaised)
            .clipShape(RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous)
                    .stroke(Color.paperSunk, lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }

    // MARK: - About Section

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("About"))
                .font(.brand(16, .semibold))
                .foregroundColor(.inkSoft)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                HStack(spacing: 16) {
                    Mark3DTile(size: 72)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("spanani Store")
                            .font(.brand(20, .extrabold))
                            .foregroundColor(.ink)

                        Text(L("Version %@", model.storeVersion))
                            .font(.system(size: 14))
                            .foregroundColor(.inkSoft)
                    }

                    Spacer()
                }
                .padding(16)

                Rectangle()
                    .fill(Color.paperSunk)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                HStack {
                    Text(L("License"))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.ink)

                    Spacer()

                    Text(L("Open source (AGPL-3.0)"))
                        .font(.brand(14, .semibold))
                        .foregroundColor(.inkSoft)
                }
                .padding(16)

                Rectangle()
                    .fill(Color.paperSunk)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                SwiftUI.Button {
                    showLogs = true
                } label: {
                    HStack {
                        Text(L("Logs"))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.ink)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.inkFaint)
                    }
                    .padding(16)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .background(Color.paperRaised)
            .clipShape(RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SpananiRadius.tile, style: .continuous)
                    .stroke(Color.paperSunk, lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }

    private func statusPill(text: String, color: Color) -> some View {
        Text(text)
            .font(.brand(12, .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.14))
            .clipShape(Capsule())
    }
}
