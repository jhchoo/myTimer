import ActivityKit
import BackgroundTasks
import Foundation
import SwiftUI

enum ActivityScheduler {
    static let endTaskIdentifier = "com.jhchoo.mytimer.endActivity"

    static func nextSixPM(from now: Date = .now) -> Date {
        let calendar = Calendar.current
        let todaySixPM = calendar.date(
            bySettingHour: 18,
            minute: 0,
            second: 0,
            of: now
        ) ?? now
        if now < todaySixPM {
            return todaySixPM
        }
        return calendar.date(byAdding: .day, value: 1, to: todaySixPM) ?? todaySixPM
    }

    static func scheduleAutoEnd(at endDate: Date) async {
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: endTaskIdentifier)
        let request = BGAppRefreshTaskRequest(identifier: endTaskIdentifier)
        request.earliestBeginDate = endDate
        do {
            try await BGTaskScheduler.shared.submitTaskRequest(request)
        } catch {
            print("18:00 자동 종료 예약 실패: \(error.localizedDescription)")
        }
    }

    static func cancelAutoEnd() {
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: endTaskIdentifier)
    }

    static func endAllActivities() async {
        for active in Activity<ClockAttributes>.activities {
            await active.end(nil, dismissalPolicy: .immediate)
        }
    }
}

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .backgroundTask(.appRefresh(ActivityScheduler.endTaskIdentifier)) {
            await ActivityScheduler.endAllActivities()
        }
    }
}
