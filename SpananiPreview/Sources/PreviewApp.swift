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
