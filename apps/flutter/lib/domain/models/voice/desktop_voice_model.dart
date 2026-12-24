enum VoiceModelOrigin { hex, handy, file, folder }

/// A read-only reference. The file may disappear independently of the app.
typedef DesktopVoiceModel = ({
  String path,
  String name,
  int bytes,
  VoiceModelOrigin origin,
});

enum VoiceModelProblem { unavailable, incompatible, engine, language }
