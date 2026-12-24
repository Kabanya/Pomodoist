import Cocoa
import FlutterMacOS
import UniformTypeIdentifiers

/// The app holds persistent bookmarks. Only a temporary file-specific grant
/// crosses into the bundled speech process, never a whole directory grant.
final class VoiceModelFiles {
  private let defaults = UserDefaults.standard
  private let folders = "voice.allowedFolders"
  private let files = "voice.allowedModels"
  private var sandboxed: Bool {
    ProcessInfo.processInfo.environment["APP_SANDBOX_CONTAINER_ID"] != nil ||
      NSHomeDirectory().contains("/Library/Containers/")
  }

  static func register(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "pomodoist/voice_models", binaryMessenger: messenger)
    let service = VoiceModelFiles()
    channel.setMethodCallHandler { call, result in
      do {
        switch call.method {
        case "list": result(service.list())
        case "folder": try service.choose(folder: true, result: result)
        case "pick": try service.choose(folder: false, result: result)
        case "access":
          guard let path = call.arguments as? String else { result(nil); return }
          result(try service.access(path))
        case "forget":
          if let path = call.arguments as? String {
            var entries = service.grants(service.files)
            entries.removeValue(forKey: path)
            service.defaults.set(entries, forKey: service.files)
          }
          result(nil)
        default: result(FlutterMethodNotImplemented)
        }
      } catch {
        result(FlutterError(code: "unavailable", message: nil, details: nil))
      }
    }
  }

  private func grants(_ key: String) -> [String: Data] {
    defaults.dictionary(forKey: key) as? [String: Data] ?? [:]
  }

  private func remember(_ url: URL, path: String, key: String) throws {
    var entries = grants(key)
    let options: URL.BookmarkCreationOptions = sandboxed
      ? [.withSecurityScope, .securityScopeAllowOnlyReadAccess] : []
    entries[path] = try url.bookmarkData(options: options, includingResourceValuesForKeys: nil,
                                         relativeTo: nil)
    defaults.set(entries, forKey: key)
  }

  private func choose(folder: Bool, result: FlutterResult) throws {
    let panel = NSOpenPanel()
    panel.canChooseDirectories = folder
    panel.canChooseFiles = !folder
    panel.allowsMultipleSelection = false
    if !folder { panel.allowedContentTypes = [UTType(filenameExtension: "gguf") ?? .data] }
    guard panel.runModal() == .OK, let url = panel.url else {
      if folder { result(false) } else { result(nil) }
      return
    }
    defer { url.stopAccessingSecurityScopedResource() }
    let path = url.standardizedFileURL.path
    try remember(url, path: path, key: folder ? folders : files)
    if folder { result(true) } else { result(path) }
  }

  private func withAccess<T>(_ path: String, key: String, use: (URL) throws -> T) throws -> T {
    guard let data = grants(key)[path] else {
      return try use(URL(fileURLWithPath: path))
    }
    var stale = false
    let options: URL.BookmarkResolutionOptions = sandboxed
      ? [.withSecurityScope, .withoutUI] : [.withoutUI]
    let url = try URL(resolvingBookmarkData: data, options: options, relativeTo: nil,
                      bookmarkDataIsStale: &stale)
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    if stale { try remember(url, path: path, key: key) }
    return try use(url)
  }

  private func list() -> [String: String] {
    var roots = Set(grants(folders).keys)
    if !sandboxed, let support = FileManager.default.urls(
      for: .applicationSupportDirectory, in: .userDomainMask).first {
      for app in ["hex", "com.pais.handy"] {
        roots.insert(support.appendingPathComponent("\(app)/models").path)
      }
    }
    var entries = [String: String]()
    for path in roots {
      try? withAccess(path, key: folders) { url in
        let app = url.deletingLastPathComponent().lastPathComponent
        let source = app == "hex" ? "hex" : (app == "com.pais.handy" ? "handy" : "folder")
        let children = try FileManager.default.contentsOfDirectory(
          at: url, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles])
        for file in children where file.pathExtension.lowercased() == "gguf" {
          // Keep the original root key so a moved directory still resolves.
          entries[URL(fileURLWithPath: path).appendingPathComponent(file.lastPathComponent).path] = source
        }
      }
    }
    return entries
  }

  private func access(_ path: String) throws -> Any? {
    let parent = URL(fileURLWithPath: path).deletingLastPathComponent().path
    let folder = grants(folders)[parent] != nil && grants(files)[path] == nil
    return try withAccess(folder ? parent : path, key: folder ? folders : files) { root -> Any? in
      let file = folder ? root.appendingPathComponent(URL(fileURLWithPath: path).lastPathComponent) : root
      let info = try file.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
      guard info.isRegularFile == true, let size = info.fileSize else { return nil }
      let handle = try FileHandle(forReadingFrom: file)
      defer { try? handle.close() }
      guard try handle.read(upToCount: 4) == Data("GGUF".utf8) else {
        return FlutterError(code: "invalid", message: nil, details: nil)
      }
      let token = try file.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
      return ["bytes": size, "bookmark": FlutterStandardTypedData(bytes: token)] as [String: Any]
    }
  }
}
