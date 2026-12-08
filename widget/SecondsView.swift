import ActivityKit
import SwiftUI
import WidgetKit

struct SecondsView: View {
    var fontSize: CGFloat = 13
    var compactWidth: CGFloat? = nil

    var body: some View {
        Text(.currentDate, format: .dateTime.second(.twoDigits))
            .font(.system(size: fontSize, weight: .semibold))
            .monospacedDigit()
            .foregroundStyle(.orange)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.trailing)
            .frame(width: compactWidth, alignment: .trailing)
    }
}

struct ClockLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ClockAttributes.self) { context in
            if !context.isStale {
                SecondsView(fontSize: 36)
                    .padding()
            }
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    if !context.isStale {
                        SecondsView(fontSize: 36)
                    }
                }
            } compactLeading: {
                if !context.isStale {
                    SecondsView(fontSize: 13, compactWidth: 26)
                }
            } compactTrailing: {
                EmptyView()
            } minimal: {
                if !context.isStale {
                    SecondsView(fontSize: 13, compactWidth: 26)
                }
            }
            .contentMargins(.all, 0, for: .compactLeading)
            .contentMargins(.all, 0, for: .compactTrailing)
        }
    }
}
