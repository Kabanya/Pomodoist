// One short-lived process per operation. A malformed or truncated memory-mapped
// model must not take down Flutter. Never log the input path, audio or result.
#include <transcribe.h>

#include <cstdint>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#endif
#ifdef __APPLE__
std::string resolveBookmark(const std::string& data);
#endif

namespace {
constexpr int kInvalid = 2, kLanguage = 3, kFailed = 4;

// All supported desktop targets are little endian. Each field starts with
// a 32-bit length. The first is a UTF-8 path (macOS: an implicit bookmark),
// followed for transcription by 16 kHz mono float32 sample blocks.
bool readSize(uint32_t& size) {
  return bool(std::cin.read(reinterpret_cast<char*>(&size), sizeof(size)));
}

const char* languageFor(const transcribe_capabilities& caps,
                        const std::string& locale) {
  const auto base = locale.substr(0, locale.find_first_of("-_"));
  const char* match = nullptr;
  for (int i = 0; i < caps.n_languages; ++i) {
    const std::string code = caps.languages[i];
    if (code == locale) return caps.languages[i];
    if (!match && code.substr(0, code.find('-')) == base)
      match = caps.languages[i];
  }
  if (match || caps.supports_language_detect) return match;
  return caps.n_languages == 1 ? caps.languages[0] : nullptr;
}

int run(const std::string& operation, const std::string& locale) {
  uint32_t length;
  if (!readSize(length) || !length || length > 1024 * 1024) return kInvalid;
  std::string path(length, '\0');
  if (!std::cin.read(path.data(), length)) return kInvalid;
#ifdef __APPLE__
  path = resolveBookmark(path);
#endif
  if (path.empty() || path.find('\0') != std::string::npos) return kInvalid;

  transcribe_model_load_params load;
  transcribe_model_load_params_init(&load);
  load.metadata_only = operation == "inspect";
  transcribe_model* raw = nullptr;
  if (transcribe_model_load_file(path.c_str(), &load, &raw) != TRANSCRIBE_OK)
    return kInvalid;
  std::unique_ptr<transcribe_model, decltype(&transcribe_model_free)> model(
      raw, transcribe_model_free);
  transcribe_capabilities caps;
  transcribe_capabilities_init(&caps);
  if (!(transcribe_model_roles(raw) & TRANSCRIBE_ROLE_ASR) ||
      transcribe_model_get_capabilities(raw, &caps) != TRANSCRIBE_OK ||
      caps.native_sample_rate != 16000)
    return kInvalid;
  auto printName = [raw]() {
    const char* name = transcribe_model_meta_val_str(raw, "general.name");
    std::cout << (*name ? name : transcribe_model_variant_string(raw));
  };
  if (load.metadata_only) {
    printName();
    return 0;
  }

  transcribe_session_params options;
  transcribe_session_params_init(&options);
  options.n_threads = 4;
  transcribe_session* handle = nullptr;
  if (transcribe_session_init(raw, &options, &handle) != TRANSCRIBE_OK)
    return kInvalid;
  std::unique_ptr<transcribe_session, decltype(&transcribe_session_free)>
      session(handle, transcribe_session_free);
  if (operation == "validate") {
    printName();
    return 0;
  }
  if (operation != "transcribe") return kInvalid;

  transcribe_run_params params;
  transcribe_run_params_init(&params);
  params.language = languageFor(caps, locale);
  params.timestamps = TRANSCRIBE_TIMESTAMPS_NONE;
  if (!params.language && !caps.supports_language_detect &&
      caps.n_languages > 0)
    return kLanguage;
  std::string result;
  while (readSize(length)) {
    if (length == 0) {
      std::cout << result;
      return 0;
    }
    if (length > 16000 * 25) return kFailed;
    std::vector<float> audio(length);
    if (!std::cin.read(reinterpret_cast<char*>(audio.data()),
                       length * sizeof(float)))
      return kFailed;
    auto status = transcribe_run(handle, audio.data(), length, &params);
    if (status == TRANSCRIBE_ERR_UNSUPPORTED_LANGUAGE) return kLanguage;
    if (status != TRANSCRIBE_OK) return kFailed;
    const char* text = transcribe_full_text(handle);
    if (text && *text) {
      if (!result.empty()) result += ' ';
      result += text;
    }
  }
  return kFailed;
}
}  // namespace

int main(int argc, char** argv) {
#ifdef _WIN32
  _setmode(_fileno(stdin), _O_BINARY);
  _setmode(_fileno(stdout), _O_BINARY);
#endif
  return argc == 3 ? run(argv[1], argv[2]) : kInvalid;
}
