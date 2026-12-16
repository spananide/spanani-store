import SwiftUI

// MARK: - SettingsView

struct SettingsView: View {
    @State private var refreshTick = 0
    @State private var isConfirmRemoveCertPresented = false
    @State private var isLCSettingsPresented = false
    @State private var isTweaksPresented = false
    @State private var isLogsPresented = false

    var body: some View {
        let _ = refreshTick
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                signingSection
                    .id(refreshTick)
                renewalSection
                advancedSection
                aboutSection
            }
            .padding(.top, 16)
            .padding(.bottom, 140)
        }
        .background(Color.paper)
        .onAppear {
            refreshTick += 1
        }
        .confirmationDialog(
            L("Remove the signing certificate?"),
            isPresented: $isConfirmRemoveCertPresented,
            titleVisibility: .visible
        ) {
            Button(L("Remove"), role: .destructive) {
                SpananiEngine.removeCertificate()
                refreshTick += 1
            }
            Button(L("Cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $isLCSettingsPresented) {
            LCSettingsView()
                .environmentObject(DataManager.shared.model)
                .environmentObject(LCAppSortManager.shared)
        }
        .sheet(isPresented: $isLogsPresented) {
            LogsView()
        }
        .sheet(isPresented: $isTweaksPresented) {
            LCTweaksView()
                .environmentObject(DataManager.shared.model)
                .environmentObject(LCAppSortManager.shared)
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

    // MARK: - Signing Section

    private var signingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("Signing certificate"))
                .font(.brand(16, .semibold))
                .foregroundColor(.inkSoft)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                HStack {
                    Text(L("Certificate"))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.ink)

                    Spacer()

                    statusPill(
                        text: SpananiEngine.hasCertificate ? L("Imported") : L("Not imported"),
                        color: SpananiEngine.hasCertificate ? .success : .warning
                    )
                }
                .padding(16)

                if let date = SpananiEngine.certificateDate {
                    Rectangle()
                        .fill(Color.paperSunk)
                        .frame(height: 1)
                        .padding(.horizontal, 16)

                    HStack {
                        Text(L("Updated"))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.ink)

                        Spacer()

                        Text(shortDateString(from: date))
                            .font(.brand(14, .semibold))
                            .foregroundColor(.inkSoft)
                    }
                    .padding(16)
                }

                Rectangle()
                    .fill(Color.paperSunk)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                Text(L("Your signing certificate comes from spanani Installer. If it's missing or expired, connect your iPhone and run spanani Installer on your PC again."))
                    .font(.system(size: 13))
                    .foregroundColor(.inkSoft)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)

                if SpananiEngine.hasCertificate {
                    Rectangle()
                        .fill(Color.paperSunk)
                        .frame(height: 1)
                        .padding(.horizontal, 16)

                    Button {
                        isConfirmRemoveCertPresented = true
                    } label: {
                        HStack {
                            Text(L("Remove certificate"))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.danger)
                            Spacer()
                            Image(systemName: "trash")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.danger)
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

    // MARK: - Renewal Section

    private var renewalSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("Renewal"))
                .font(.brand(16, .semibold))
                .foregroundColor(.inkSoft)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                HStack {
                    Text(L("App expires"))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.ink)

                    Spacer()

                    if let expiry = SpananiEngine.appExpiryDate {
                        Text(shortDateTimeString(from: expiry))
                            .font(.brand(14, .semibold))
                            .foregroundColor(.inkSoft)

                        expiryStatusPill(for: expiry)
                    } else {
                        Text(L("Unknown"))
                            .font(.brand(14, .semibold))
                            .foregroundColor(.inkSoft)
                    }
                }
                .padding(16)

                if SpananiEngine.appExpiryDate != nil {
                    Rectangle()
                        .fill(Color.paperSunk)
                        .frame(height: 1)
                        .padding(.horizontal, 16)

                    VStack(alignment: .leading, spacing: 6) {
                        Toggle(L("Remind me before it expires"), isOn: Binding(
                            get: { SpananiEngine.expiryReminderEnabled },
                            set: {
                                UserDefaults.standard.set($0, forKey: SpananiEngine.expiryReminderKey)
                                SpananiEngine.updateExpiryReminder()
                                refreshTick += 1
                            }
                        ))
                        .tint(.brand)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.ink)

                        Text(L("Free Apple ID apps expire after 7 days. Renew by running the installer on your PC again."))
                            .font(.system(size: 13))
                            .foregroundColor(.inkSoft)
                    }
                    .padding(16)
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

    // MARK: - Advanced Section

    private var advancedSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("Advanced"))
                .font(.brand(16, .semibold))
                .foregroundColor(.inkSoft)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                Button {
                    isLCSettingsPresented = true
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(L("LiveContainer settings"))
                                .font(.brand(16, .semibold))
                                .foregroundColor(.ink)

                            Text(L("Containers, JIT-less diagnose, multitasking"))
                                .font(.system(size: 13))
                                .foregroundColor(.inkSoft)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.inkFaint)
                    }
                    .padding(16)
                }
                .buttonStyle(.plain)

                Rectangle()
                    .fill(Color.paperSunk)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                Button {
                    isTweaksPresented = true
                } label: {
                    HStack {
                        Text(L("Tweaks"))
                            .font(.brand(16, .semibold))
                            .foregroundColor(.ink)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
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

                        let versionString = Bundle(url: Bundle.main.bundleURL.appendingPathComponent("Frameworks/SideStoreApp.framework"))?.infoDictionary?["CFBundleShortVersionString"] as? String ?? (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.0"
                        Text(L("Version %@", versionString))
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

                Button { isLogsPresented = true } label: {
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

    private func shortDateTimeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func expiryStatusPill(for expiry: Date) -> some View {
        let isPast = expiry <= Date()
        let days = max(1, SpananiEngine.daysUntilExpiry() ?? 0)
        let text = isPast ? L("expired") : (days == 1 ? L("in 1 day") : L("in %d days", days))
        let color: Color = isPast ? .danger : (days >= 3 ? .success : .warning)
        return statusPill(text: text, color: color)
    }

    private func shortDateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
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
