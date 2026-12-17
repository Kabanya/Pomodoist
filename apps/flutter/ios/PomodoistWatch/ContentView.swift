import SwiftUI

enum WatchPalette {
  static let focus = Color(red: 1, green: 107 / 255, blue: 94 / 255)
  static let rest = Color(red: 107 / 255, green: 224 / 255, blue: 189 / 255)
  static let surface = Color(white: 0.13)
  static let track = Color(white: 0.2)
}

struct WatchActionStyle: ButtonStyle {
  var fill: Color? = nil
  @Environment(\.isEnabled) private var isEnabled

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(.body.weight(.semibold))
      .lineLimit(1)
      .minimumScaleFactor(0.7)
      .padding(.horizontal, 6)
      .frame(maxWidth: .infinity, minHeight: 44)
      .foregroundStyle(fill == nil ? Color.white : Color.black)
      .background(fill ?? WatchPalette.surface, in: Capsule())
      .contentShape(Capsule())
      .opacity(!isEnabled ? 0.45 : configuration.isPressed ? 0.65 : 1)
  }
}

struct WatchConfirmationView: View {
  let title: Text
  let detail: Text
  let button: LocalizedStringKey
  let action: () -> Void

  var body: some View {
    VStack(spacing: 5) {
      Spacer(minLength: 0)
      Image(systemName: "checkmark.circle")
        .font(.title)
        .foregroundStyle(WatchPalette.rest)
        .accessibilityHidden(true)
      title.font(.headline)
      detail.font(.caption).foregroundStyle(.secondary)
      Spacer(minLength: 0)
      Button(button, action: action).buttonStyle(WatchActionStyle())
    }
    .multilineTextAlignment(.center)
    .padding(.horizontal, 8)
  }
}

struct WatchRootView: View {
  @EnvironmentObject private var store: WatchCompanionStore
  @State private var widgetScreen: String?

  var body: some View {
    TabView(selection: $store.selectedTab) {
      FocusTabView()
        .tag(WatchTab.focus)
      NavigationStack {
        WatchTaskListView(title: Text("browse.today"), tasks: store.snapshot.tasks.today)
      }
      .tag(WatchTab.today)
      AddTaskTabView()
        .tag(WatchTab.add)
      BrowseTabView()
        .tag(WatchTab.browse)
    }
    .tint(WatchPalette.focus)
    .onOpenURL { url in
      guard url.scheme == pomodoistFocusURLScheme else { return }
      if url.host == "focus" {
        widgetScreen = nil
        store.selectedTab = .focus
      }
      if url.host == "widget", let screen = URLComponents(url: url, resolvingAgainstBaseURL: false)?
        .queryItems?.first(where: { $0.name == "screen" })?.value,
        ["tasks", "habits", "day", "progress"].contains(screen) {
        widgetScreen = screen
      }
    }
    .sheet(isPresented: Binding(get: { widgetScreen != nil }, set: { if !$0 { widgetScreen = nil } })) {
      NavigationStack {
        WatchWidgetDetails(screen: widgetScreen ?? "tasks") { widgetScreen = nil }
          .environmentObject(store)
      }
    }
  }
}

private struct WatchWidgetDetails: View {
  @EnvironmentObject private var store: WatchCompanionStore
  let screen: String
  let onShowFocus: () -> Void
  private var data: PomodoistWidgetSnapshot? {
    let value = store.snapshot.widgets ?? PomodoistFocusSnapshotStore().load().widgets
    return value?.isCurrent(on: Date()) == true ? value : nil
  }
  private var title: String {
    pomodoistLocalized(screen == "habits" ? "Habits" : screen == "progress" ? "Progress" : screen == "day" ? "Day" : "Tasks")
  }

  var body: some View {
    List {
      if screen == "tasks" {
        let tasks = store.snapshot.tasks.today.isEmpty ? store.snapshot.tasks.inbox : store.snapshot.tasks.today
        if tasks.isEmpty { Text("browse.empty").foregroundStyle(.secondary) }
        ForEach(tasks) { task in
          WatchTaskRow(task: task, onShowFocus: onShowFocus)
        }
      } else if let data {
        if screen == "habits" {
          Text("\(data.completedHabits) / \(data.totalHabits)").font(.title.bold()).monospacedDigit()
          ForEach(data.habits) { habit in
            Label {
              VStack(alignment: .leading) {
                Text(habit.title)
                Text("\(habit.count) / \(habit.target)").font(.caption).foregroundStyle(.secondary)
              }
            } icon: { Image(systemName: habit.completed ? "checkmark.circle.fill" : "circle") }
          }
        } else if screen == "day" {
          ForEach(data.agenda) { task in
            VStack(alignment: .leading) {
              if let date = task.start.flatMap(PomodoistDateCoding.date) {
                Text(date, style: .time).font(.caption).foregroundStyle(.secondary)
              }
              Text(task.title)
            }
          }
          if data.agenda.isEmpty { Text(pomodoistLocalized("Nothing scheduled")) }
        } else {
          Text(pomodoistLocalized("Focus this week")).font(.caption)
          Text(Duration.seconds(data.focusSeconds).formatted(.units(allowed: [.hours, .minutes])))
            .font(.title2.bold()).monospacedDigit()
          Text(String(format: pomodoistLocalized("%d tasks today"), data.completedTasks))
          ForEach(data.week) { day in
            if let date = day.date {
              HStack {
                Text(date, format: .dateTime.weekday(.abbreviated))
                Spacer()
                Text(Duration.seconds(max(0, day.focusSeconds)).formatted(.units(allowed: [.hours, .minutes])))
                  .font(.caption).foregroundStyle(.secondary)
              }
            }
          }
        }
      } else {
        Text(pomodoistLocalized("Open Pomodoist to update"))
      }
    }.navigationTitle(title)
  }
}

struct BrowseTabView: View {
  @EnvironmentObject private var store: WatchCompanionStore

  var body: some View {
    NavigationStack {
      List {
        if store.messageIsError, let message = store.errorMessage {
          Label(message, systemImage: "exclamationmark.triangle")
            .font(.caption)
            .foregroundStyle(WatchPalette.focus)
        } else if !store.pendingCommands.isEmpty {
          Label("sync.statusQueued", systemImage: "clock")
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        NavigationLink {
          WatchTaskListView(title: Text("browse.upcoming"), tasks: store.snapshot.tasks.upcoming)
        } label: {
          BrowseRow(title: "browse.upcoming", systemImage: "calendar", count: store.snapshot.tasks.upcoming.count)
        }
        NavigationLink {
          WatchTaskListView(title: Text("browse.inbox"), tasks: store.snapshot.tasks.inbox)
        } label: {
          BrowseRow(title: "browse.inbox", systemImage: "tray", count: store.snapshot.tasks.inbox.count)
        }
        NavigationLink {
          ProjectListView(projects: store.snapshot.projects)
        } label: {
          BrowseRow(title: "browse.projects", systemImage: "folder", count: store.snapshot.projects.count)
        }
      }
      .navigationTitle(Text("browse.title"))
    }
  }
}

struct BrowseRow: View {
  var title: LocalizedStringKey
  var systemImage: String
  var count: Int

  var body: some View {
    Label {
      HStack {
        Text(title)
        Spacer()
        Text("\(count)")
          .foregroundStyle(.secondary)
      }
    } icon: {
      Image(systemName: systemImage)
        .foregroundStyle(WatchPalette.focus)
    }
  }
}

struct WatchTaskListView: View {
  var title: Text
  var tasks: [WatchTask]

  var body: some View {
    List {
      if tasks.isEmpty {
        Text("browse.empty")
          .foregroundStyle(.secondary)
      } else {
        ForEach(tasks) { task in
          WatchTaskRow(task: task)
        }
      }
    }
    .navigationTitle(title)
  }
}

struct ProjectListView: View {
  @EnvironmentObject private var store: WatchCompanionStore
  var projects: [WatchProject]

  var body: some View {
    List(projects) { project in
      NavigationLink {
        WatchTaskListView(
          title: Text(project.displayName),
          tasks: store.snapshot.tasks.byProject[project.id] ?? []
        )
      } label: {
        HStack {
          Image(systemName: "folder")
            .foregroundStyle(WatchPalette.focus)
          Text(project.displayName)
            .lineLimit(1)
          Spacer()
          Text("\(project.openTaskCount)")
            .foregroundStyle(.secondary)
        }
      }
    }
    .navigationTitle(Text("browse.projects"))
  }
}

struct WatchTaskRow: View {
  @EnvironmentObject private var store: WatchCompanionStore
  @State private var showingReplaceConfirmation = false
  let task: WatchTask
  var onShowFocus: () -> Void = {}

  private var focusAction: WatchTaskFocusAction {
    WatchTaskFocusAction.resolve(focus: store.snapshot.focus, taskId: task.id)
  }

  private var activeLabel: LocalizedStringKey {
    let interval = store.snapshot.focus.interval
    if interval?.status == "paused" { return "focus.paused" }
    if interval?.status == "ready" { return "focus.ready" }
    return interval?.type == "work" ? "focus.inProgress" : "focus.break"
  }

  var body: some View {
    HStack(spacing: 0) {
      Button {
        store.send(task.completed ? WatchCommand.uncompleteTask(task.id) : WatchCommand.completeTask(task.id))
      } label: {
        Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
          .font(.title3)
          .foregroundStyle(task.completed ? WatchPalette.rest : Color.secondary)
          .frame(width: 40, height: 44)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityLabel(task.completed ? Text("task.reopen") : Text("Complete task"))
      .accessibilityValue(Text(task.content))

      VStack(alignment: .leading, spacing: 3) {
        Text(task.content)
          .font(.body.weight(.medium))
          .lineLimit(2)
          .strikethrough(task.completed)
          .foregroundStyle(task.completed ? Color.secondary : Color.primary)
          .privacySensitive()
        details
          .font(.caption2)
          .monospacedDigit()
          .foregroundStyle(.secondary)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .accessibilityElement(children: .combine)

      if !task.completed {
        Button(action: handlePlay) {
          Image(systemName: focusAction == .showCurrent ? "timer" : "play.fill")
            .font(.body.weight(.semibold))
            .foregroundStyle(WatchPalette.focus)
            .frame(width: 40, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(focusAction == .showCurrent ? Text("focus.show") : Text("focus.startTask"))
        .accessibilityValue(Text(task.content))
      }
    }
    .padding(.vertical, 4)
    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
    .confirmationDialog(
      Text("focus.replaceTitle"),
      isPresented: $showingReplaceConfirmation,
      titleVisibility: .visible
    ) {
      Button("focus.replaceAction", role: .destructive) {
        startFocus(replaceActive: true)
      }
      Button("common.cancel", role: .cancel) {}
    }
  }

  @ViewBuilder private var details: some View {
    if task.completed {
      Text("task.done")
    } else if focusAction == .showCurrent {
      Text(activeLabel).foregroundStyle(WatchPalette.focus)
    } else {
      HStack(spacing: 4) {
        if let schedule = task.schedule {
          if let start = schedule.start.flatMap(WatchDateCoding.date) {
            if Calendar.current.isDateInToday(start) {
              Text(start, style: .time)
            } else {
              Text(start, format: .dateTime.day().month(.abbreviated).hour().minute())
            }
          } else if let date = schedule.localDay {
            if Calendar.current.isDateInToday(date) {
              Text("All day")
            } else {
              Text(date, format: .dateTime.day().month(.abbreviated))
            }
          }
        }
        if let estimate = task.estimatedFocusIntervals {
          Text(verbatim: "\(task.completedFocusIntervals)/\(estimate)")
            .accessibilityLabel(Text("focus.progress"))
            .accessibilityValue(Text(verbatim: "\(task.completedFocusIntervals)/\(estimate)"))
        }
      }
    }
  }

  private func handlePlay() {
    switch focusAction {
    case .start:
      startFocus(replaceActive: false)
    case .showCurrent:
      showFocus()
    case .confirmReplacement:
      showingReplaceConfirmation = true
    }
  }

  private func startFocus(replaceActive: Bool) {
    store.send(WatchCommand.focusStartDefault(
      presetId: store.snapshot.focus.presetId,
      taskId: task.id,
      projectId: task.projectId,
      targetWorkIntervals: task.estimatedFocusIntervals ?? 1,
      replaceActive: replaceActive
    ))
    if store.snapshot.focus.run?.taskId == task.id { showFocus() }
  }

  private func showFocus() {
    onShowFocus()
    store.selectedTab = .focus
  }
}
