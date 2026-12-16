import SwiftUI
import SpananiUI

@main
struct PreviewApp: App {
    @StateObject private var model: StoreModel
    private let initialTab: Int
    private let initialDetail: Int?
    private let initialSubmit: Bool

    init() {
        // "-onboarding <page>" shows the onboarding; without it the screenshots skip it
        UserDefaults.standard.set(UserDefaults.standard.object(forKey: "onboarding") == nil, forKey: "spanani.onboarded")

        let tab: Int
        if UserDefaults.standard.object(forKey: "tab") != nil {
            tab = UserDefaults.standard.integer(forKey: "tab")
        } else {
            tab = 0
        }
        initialTab = tab

        if UserDefaults.standard.object(forKey: "detail") != nil {
            initialDetail = UserDefaults.standard.integer(forKey: "detail")
        } else {
            initialDetail = nil
        }

        initialSubmit = UserDefaults.standard.bool(forKey: "submit")

        let store = MainActor.assumeIsolated { () -> StoreModel in
            SpLog.add("Preview started")
            SpLog.add("Install start: Delta 1.6")
            SpLog.add("Error: Could not connect [NSURLErrorDomain -1004]")
            let model = DemoData.makeModel()
            if UserDefaults.standard.bool(forKey: "lc") {
                model.isLiveContainer = true
            }
            if UserDefaults.standard.object(forKey: "expires") != nil {
                model.isLiveContainer = true
                model.storeExpiresAt = Date().addingTimeInterval(TimeInterval(UserDefaults.standard.integer(forKey: "expires")) * 3600)
            }
            if UserDefaults.standard.bool(forKey: "justInstalled"),
               let item = model.installed.last {
                model.newInstalls = [item.id]
                if tab != 1 {
                    model.toast = item
                }
            }
            if let latest = UserDefaults.standard.string(forKey: "storeUpdate") {
                model.storeVersion = "0.13.0"
                model.latestStoreVersion = latest
            }
            if UserDefaults.standard.bool(forKey: "submissions") {
                let firstID = model.apps.first?.id
                let firstName = model.apps.first?.name ?? "FMHY"
                let now = Date()
                model.submissions = [
                    SubmissionRecord(id: "sub1pending01", appName: "RetroArch", date: now.addingTimeInterval(-3600), status: "pending"),
                    SubmissionRecord(id: "sub2added0002", appName: firstName, date: now.addingTimeInterval(-86400 * 2), status: "added", bundleId: firstID),
                    SubmissionRecord(id: "sub3declined3", appName: "Paid App", date: now.addingTimeInterval(-86400 * 5), status: "declined")
                ]
            }
            if UserDefaults.standard.bool(forKey: "wishes") {
                let firstID = model.apps.first?.id
                let firstName = model.apps.first?.name ?? "FMHY"
                model.wishes = [
                    WishItem(id: "wish1", name: "Dolphin", votes: 42, status: "open"),
                    WishItem(id: "wish2", name: "UTM", votes: 29, status: "open"),
                    WishItem(id: "wish3", name: firstName, votes: 18, status: "added", bundleId: firstID),
                    WishItem(id: "wish4", name: "Kodi", votes: 7, status: "open")
                ]
                model.votedWishes = ["wish1"]
            }
            if UserDefaults.standard.bool(forKey: "sizeWarning"),
               let firstApp = model.apps.first {
                model.sizeWarning = SizeWarning(
                    app: firstApp,
                    needed: 2_200_000_000,
                    free: 1_100_000_000,
                    notEnoughSpace: true
                )
            }
            return model
        }
        _model = StateObject(wrappedValue: store)
    }

    var body: some Scene {
        WindowGroup {
            SpananiRoot(
                model: model,
                initialTab: initialTab,
                initialDetail: initialDetail,
                initialSubmit: initialSubmit
            )
        }
    }
}
