import SwiftUI

struct FocusTabView: View {
  @EnvironmentObject private var store: WatchCompanionStore
  @Environment(\.isLuminanceReduced) private var reduced
  @State private var completedGoal: Int?

  private var focus: WatchFocusSnapshot { store.snapshot.focus }
  private var isBreak: Bool { focus.active && focus.interval.map { $0.type != "work" } == true }

  private var heading: LocalizedStringKey {
    if focus.active, focus.interval?.status == "paused" { return "focus.pause" }
    return isBreak ? "focus.break" : "focus.title"
  }

  var body: some View {
    NavigationStack {
      Group {
        if focus.active, let interval = focus.interval {
          TimelineView(.periodic(from: .now, by: reduced ? 60 : 1)) { timeline in
            if let timer = WatchTimerDisplay(focus: focus, now: timeline.date) {
              WatchActiveTimer(
                timer: timer,
                taskTitle: store.snapshot.focusTaskTitle,
                workSeconds: focus.workSeconds,
                reduced: reduced || timeline.cadence == .minutes
              ) { goal in
                completedGoal = goal
              }
            }
          }
          .id(interval.id)
        } else if let goal = completedGoal {
          WatchConfirmationView(
            title: Text("focus.finished"),
            detail: intervalPosition(goal, goal),
            button: "common.done"
          ) { completedGoal = nil }
        } else {
          startView
        }
      }
      .navigationTitle(Text(heading))
    }
    .tint(isBreak ? WatchPalette.rest : WatchPalette.focus)
    .onChange(of: focus.active) { _, active in
      if active { completedGoal = nil }
    }
    .sensoryFeedback(.success, trigger: focus.interval?.type) { previous, current in
      previous != nil && current != nil && store.selectedTab == .focus
    }
    .sensoryFeedback(.success, trigger: completedGoal) { _, goal in goal != nil }
  }

  private var startView: some View {
    VStack(spacing: 6) {
      VStack(spacing: 2) {
        timerDigits(seconds: focus.workSeconds, size: 46)
        HStack(spacing: 4) {
          Text("focus.break")
          Text(shortDuration(focus.breakSeconds))
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
      }
      .frame(maxHeight: .infinity)
      Button {
        store.selectedTab = store.snapshot.tasks.today.isEmpty ? .browse : .today
      } label: {
        HStack(spacing: 5) {
          Image(systemName: "checklist").foregroundStyle(WatchPalette.focus)
          Text("focus.chooseTask")
        }
      }
      .buttonStyle(WatchActionStyle())
      Button {
        store.send(WatchCommand.focusStartDefault(presetId: focus.presetId))
      } label: {
        HStack(spacing: 5) {
          Image(systemName: "play.fill")
          Text("focus.start")
        }
      }
      .buttonStyle(WatchActionStyle(fill: WatchPalette.focus))
    }
    .padding(.horizontal, 8)
  }
}

private struct WatchActiveTimer: View {
  @EnvironmentObject private var store: WatchCompanionStore
  @State private var showingActions = false
  @State private var confirmingStop = false

  let timer: WatchTimerDisplay
  let taskTitle: String?
  let workSeconds: Int
  let reduced: Bool
  let onFinish: (Int) -> Void

  private var accent: Color { timer.isBreak ? WatchPalette.rest : WatchPalette.focus }

  private var nextLabel: LocalizedStringKey {
    switch timer.next {
    case .work: return "focus.toWork"
    case .rest: return "focus.toBreak"
    case .finish: return "focus.complete"
    }
  }

  private var actionLabel: LocalizedStringKey {
    switch timer.primary {
    case .pause: return "focus.pause"
    case .resume: return "focus.resume"
    case .start: return "focus.start"
    case .complete: return nextLabel
    }
  }

  private var actionIcon: String {
    switch timer.primary {
    case .pause: return "pause.fill"
    case .resume, .start: return "play.fill"
    case .complete: return "checkmark"
    }
  }

  var body: some View {
    VStack(spacing: 5) {
      GeometryReader { geometry in
        // Only the upper 82% of the circle is drawn. Reserve the rest for controls.
        let diameter = min(geometry.size.width, geometry.size.height / 0.84)
        let line = max(4, diameter * 0.037)
        let stroke = StrokeStyle(lineWidth: line, lineCap: .round)
        ZStack {
          TimerArc(fraction: 1).stroke(WatchPalette.track, style: stroke)
          TimerArc(fraction: timer.progress).stroke(accent, style: stroke)
          dialText(diameter: diameter)
        }
        .frame(width: max(0, diameter - line), height: max(0, diameter - line))
        .frame(width: diameter, height: diameter)
        .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
      }
      if !reduced {
        controls
      }
    }
    .padding(.horizontal, 6)
    .padding(.top, 2)
  }

  private func dialText(diameter: CGFloat) -> some View {
    let captionSize = min(15, max(11, diameter * 0.085))
    return VStack(spacing: diameter * 0.025) {
      if timer.isBreak {
        Image(systemName: "cup.and.saucer.fill")
          .foregroundStyle(accent)
          .accessibilityLabel(Text("focus.break"))
      } else {
        intervalPosition(timer.current, timer.target)
          .foregroundStyle(accent)
          .monospacedDigit()
          .accessibilityLabel(Text("focus.progress"))
          .accessibilityValue(intervalPosition(timer.current, timer.target))
      }

      if reduced {
        Text(Duration.seconds((timer.remaining + 59) / 60 * 60).formatted(.units(allowed: [.minutes])))
          .font(.system(size: diameter * 0.24, weight: .semibold, design: .rounded))
          .monospacedDigit()
      } else {
        timerDigits(seconds: timer.remaining, size: diameter * 0.27)
        if timer.isBreak {
          HStack(spacing: 4) {
            if timer.next == .finish {
              if timer.isLongBreak {
                Text("focus.longBreak")
              } else {
                Text("focus.shortBreak")
              }
            } else {
              Text("Next")
              Text(shortDuration(workSeconds))
            }
          }
          .foregroundStyle(.secondary)
        } else if let taskTitle, !taskTitle.isEmpty {
          Text(taskTitle)
            .foregroundStyle(.secondary)
            .privacySensitive()
        } else {
          Text("focus.work").foregroundStyle(.secondary)
        }
      }
    }
    .font(.system(size: captionSize, weight: .medium))
    .lineLimit(1)
    .minimumScaleFactor(0.8)
    .frame(width: diameter * 0.78)
  }

  private var controls: some View {
    HStack(spacing: 6) {
      Button(action: primaryAction) {
        ViewThatFits(in: .horizontal) {
          HStack(spacing: 5) {
            Image(systemName: actionIcon)
            Text(actionLabel)
          }
          Text(actionLabel)
        }
      }
      .buttonStyle(WatchActionStyle(fill: accent))
      .accessibilityLabel(Text(actionLabel))
      .disabled(!timer.primaryEnabled)
      Button {
        showingActions = true
      } label: {
        Image(systemName: "ellipsis")
      }
      .buttonStyle(WatchActionStyle())
      .frame(width: 44)
      .accessibilityLabel(Text("focus.actions"))
      .confirmationDialog("focus.actions", isPresented: $showingActions, titleVisibility: .visible) {
        if timer.canComplete {
          Button(nextLabel, action: complete)
        }
        Button("focus.restart") { send(WatchCommand.focusRestartInterval()) }
        Button("focus.stop", role: .destructive) { confirmingStop = true }
        Button("common.cancel", role: .cancel) {}
      }
    }
    .alert("focus.confirmStop", isPresented: $confirmingStop) {
      Button("focus.stop", role: .destructive) { send(WatchCommand.focusStop()) }
      Button("common.cancel", role: .cancel) {}
    }
  }

  private func primaryAction() {
    guard timer.primaryEnabled else { return }
    switch timer.primary {
    case .pause: send(WatchCommand.focusPause())
    case .resume: send(WatchCommand.focusResume())
    case .start: send(WatchCommand.focusRestartInterval())
    case .complete: complete()
    }
  }

  private func send(_ command: [String: Any]) {
    guard store.snapshot.focus.interval?.id == timer.intervalID else { return }
    store.send(command)
  }

  private func complete() {
    guard timer.canComplete, store.snapshot.focus.interval?.id == timer.intervalID else { return }
    store.send(WatchCommand.focusComplete()) { reply in
      if reply["ok"] as? Bool == true, !store.snapshot.focus.active, timer.next == .finish {
        onFinish(timer.target)
      }
    }
  }
}

private struct TimerArc: Shape {
  let fraction: Double

  func path(in rect: CGRect) -> Path {
    var path = Path()
    path.addArc(
      center: CGPoint(x: rect.midX, y: rect.midY),
      radius: min(rect.width, rect.height) / 2,
      startAngle: .degrees(140),
      endAngle: .degrees(140 + 260 * min(1, max(0.0001, fraction))),
      clockwise: false
    )
    return path
  }
}

private func intervalPosition(_ current: Int, _ target: Int) -> Text {
  Text(verbatim: String(format: String(localized: "focus.position"), Int64(current), Int64(target)))
}

private func shortDuration(_ seconds: Int) -> String {
  Duration.seconds(seconds).formatted(.units(allowed: [.minutes, .seconds], width: .abbreviated))
}

private func timerDigits(seconds: Int, size: CGFloat) -> some View {
  Text(verbatim: String(format: "%02d:%02d", seconds / 60, seconds % 60))
    .font(.system(size: size, weight: .semibold, design: .rounded))
    .monospacedDigit()
    .lineLimit(1)
    .minimumScaleFactor(0.6)
    .accessibilityLabel(Text(shortDuration(seconds)))
}
