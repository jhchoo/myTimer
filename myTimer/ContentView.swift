import ActivityKit
import Foundation
import SwiftUI
import UIKit

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var activity: Activity<ClockAttributes>?

    private var isRunning: Bool {
        activity != nil
    }

    var body: some View {
        VStack(spacing: 40) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(context.date, format: .dateTime.hour().minute().second())
                    .font(.system(size: 56, weight: .bold, design: .monospaced))
            }

            Button {
                Task {
                    if isRunning {
                        await stopAndExit()
                    } else {
                        await startAndMinimize()
                    }
                }
            } label: {
                Text(isRunning ? "종료" : "시작")
                    .font(.system(size: 32, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 84)
            }
            .buttonStyle(.borderedProminent)
            .tint(isRunning ? .red : .blue)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 32)
        }
        .task {
            await syncActivityState()
        }
        .task(id: activity?.id) {
            await autoEndAtStaleDateIfNeeded()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task {
                    await syncActivityState()
                }
            }
        }
    }

    @MainActor
    private func syncActivityState() async {
        guard let existing = Activity<ClockAttributes>.activities.first(where: { $0.activityState == .active }) else {
            activity = nil
            return
        }

        if let staleDate = existing.content.staleDate, Date.now >= staleDate {
            ActivityScheduler.cancelAutoEnd()
            await ActivityScheduler.endAllActivities()
            activity = nil
            return
        }

        activity = existing
    }

    @MainActor
    private func autoEndAtStaleDateIfNeeded() async {
        guard let endDate = activity?.content.staleDate else { return }
        let remaining = endDate.timeIntervalSinceNow
        if remaining > 0 {
            try? await Task.sleep(for: .seconds(remaining))
        }
        guard !Task.isCancelled else { return }
        ActivityScheduler.cancelAutoEnd()
        await ActivityScheduler.endAllActivities()
        activity = nil
    }

    @MainActor
    private func startAndMinimize() async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live Activity 권한 없음")
            return
        }

        await ActivityScheduler.endAllActivities()

        let now = Date.now
        let minuteStart = Calendar.current.dateInterval(of: .minute, for: now)?.start ?? now
        let endDate = ActivityScheduler.nextSixPM(from: now)
        let state = ClockAttributes.ContentState(start: minuteStart)

        do {
            activity = try Activity.request(
                attributes: ClockAttributes(),
                content: .init(state: state, staleDate: endDate),
                pushType: nil
            )
            await ActivityScheduler.scheduleAutoEnd(at: endDate)
            print("Live Activity 시작 성공: \(String(describing: activity?.id)), 종료 예정: \(endDate)")
        } catch {
            print("Live Activity 시작 실패: \(error.localizedDescription)")
            return
        }

        try? await Task.sleep(for: .milliseconds(150))
        UIControl().sendAction(#selector(URLSessionTask.suspend), to: UIApplication.shared, for: nil)
    }

    @MainActor
    private func stopAndExit() async {
        ActivityScheduler.cancelAutoEnd()
        await ActivityScheduler.endAllActivities()
        activity = nil

        try? await Task.sleep(for: .milliseconds(150))
        exit(0)
    }
}
