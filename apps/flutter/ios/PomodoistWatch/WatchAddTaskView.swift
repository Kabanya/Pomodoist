import SwiftUI

struct AddTaskTabView: View {
  @EnvironmentObject private var store: WatchCompanionStore
  @Environment(\.locale) private var locale
  @State private var transcript = ""
  @State private var drafts = [WatchTaskDraft]()
  @State private var processing = false
  @State private var error: String?
  @State private var receipt: Receipt?

  private struct Receipt {
    let count: Int
    let commandID: String?
  }

  private var input: String { transcript.trimmingCharacters(in: .whitespacesAndNewlines) }

  var body: some View {
    NavigationStack {
      if let receipt {
        let queued = store.pendingCommands.contains { $0.id == receipt.commandID }
        WatchConfirmationView(
          title: queued ? Text("sync.queued") : Text("add.saved"),
          detail: Text(verbatim: String(format: String(localized: "add.count"), Int64(receipt.count))),
          button: "add.another"
        ) {
          self.receipt = nil
        }
        .navigationTitle(Text("Task"))
      } else if drafts.isEmpty {
        compose
      } else {
        review
      }
    }
    .sensoryFeedback(.success, trigger: receipt != nil) { _, shown in shown }
  }

  private var compose: some View {
    List {
      VStack(spacing: 7) {
        Label("browse.inbox", systemImage: "tray")
          .font(.caption)
          .foregroundStyle(.secondary)
        TextField("add.dictatePlaceholder", text: $transcript)
          .privacySensitive()
          .onChange(of: transcript) { _, _ in error = nil }

        feedback

        Button {
          save(WatchCommand.createQuickAdd(input), count: 1)
        } label: {
          HStack(spacing: 5) {
            Image(systemName: "plus")
            Text("add.add")
          }
        }
        .buttonStyle(WatchActionStyle(fill: WatchPalette.focus))
        .disabled(input.isEmpty)

        Button(action: analyze) {
          HStack(spacing: 5) {
            Image(systemName: "sparkles")
            Text("add.analyze")
          }
        }
        .buttonStyle(WatchActionStyle())
        .disabled(input.isEmpty)
      }
      .disabled(processing)
      .listRowBackground(Color.clear)
      .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 4, trailing: 4))

      if !store.snapshot.tasks.recentAdded.isEmpty {
        Section("add.recent") {
          ForEach(store.snapshot.tasks.recentAdded) { task in
            WatchTaskRow(task: task)
          }
        }
      }
    }
    .navigationTitle(Text("Task"))
  }

  private var review: some View {
    List {
      ForEach($drafts) { $draft in
        VStack(alignment: .leading, spacing: 4) {
          TextField("add.draft", text: $draft.quickAdd)
            .privacySensitive()
          if let description = draft.description, !description.isEmpty {
            Text(description)
              .font(.caption2)
              .foregroundStyle(.secondary)
              .privacySensitive()
          }
        }
        .swipeActions {
          Button(role: .destructive) {
            removeDraft(id: draft.id)
          } label: {
            Label("add.remove", systemImage: "trash")
          }
        }
      }

      VStack(spacing: 5) {
        feedback
        HStack(spacing: 6) {
          Button {
            drafts.removeAll()
            error = nil
          } label: {
            Image(systemName: "chevron.backward")
          }
          .buttonStyle(WatchActionStyle())
          .frame(width: 44)
          .accessibilityLabel(Text("common.cancel"))

          Button {
            save(WatchCommand.commitDrafts(drafts), count: drafts.count)
          } label: {
            HStack(spacing: 3) {
              Text("add.add")
              Text(verbatim: "(\(drafts.count))").monospacedDigit()
            }
          }
          .buttonStyle(WatchActionStyle(fill: WatchPalette.focus))
          .disabled(drafts.contains { $0.quickAdd.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        }
      }
      .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
      .listRowBackground(Color.clear)
    }
    .disabled(processing)
    .navigationTitle(Text("add.review"))
  }

  @ViewBuilder private var feedback: some View {
    if processing {
      ProgressView("add.processing").font(.caption)
    } else if let error {
      Text(error)
        .font(.caption)
        .foregroundStyle(WatchPalette.focus)
        .multilineTextAlignment(.center)
    }
  }

  private func removeDraft(id: UUID) {
    drafts.removeAll { $0.id == id }
    error = nil
  }

  private func analyze() {
    guard !processing, !input.isEmpty else { return }
    error = nil
    processing = true
    store.send(
      WatchCommand.decomposeTranscript(input, locale: locale.identifier),
      queueIfOffline: false
    ) { reply in
      processing = false
      let tasks = reply["tasks"] as? [Any] ?? []
      drafts = tasks.compactMap(WatchTaskDraft.init(value:))
      if drafts.isEmpty {
        error = String(localized: "add.textUnavailable")
      }
    }
  }

  private func save(_ command: [String: Any], count: Int) {
    guard !processing else { return }
    error = nil
    processing = true
    store.send(command) { reply in
      processing = false
      guard reply["ok"] as? Bool == true else {
        error = store.errorMessage ?? String(localized: "add.failed")
        return
      }
      transcript = ""
      drafts.removeAll()
      receipt = Receipt(count: count, commandID: command["id"] as? String)
    }
  }
}
