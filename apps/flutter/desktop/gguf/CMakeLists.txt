cmake_minimum_required(VERSION 3.16)
project(pomodoist_gguf LANGUAGES C CXX)

include(FetchContent)
if(POLICY CMP0135)
  cmake_policy(SET CMP0135 NEW)
endif()
FetchContent_Declare(transcribe_cpp
  URL https://codeload.github.com/handy-computer/transcribe.cpp/tar.gz/refs/tags/v0.6.0
  URL_HASH SHA256=ae169b69f2406878d61401c2779f7ba33e7de9328b6703362add4aabfcb28253)
set(TRANSCRIBE_BUILD_TESTS OFF)
set(TRANSCRIBE_BUILD_EXAMPLES OFF)
set(TRANSCRIBE_BUILD_SHARED OFF)
set(TRANSCRIBE_INSTALL OFF)
set(TRANSCRIBE_METAL OFF)
set(TRANSCRIBE_X86_CONSERVATIVE ON)
FetchContent_MakeAvailable(transcribe_cpp)
# Vendored ggml registers its own SDK install rules even with TRANSCRIBE_INSTALL
# off. Their relative paths use Flutter's literal $<TARGET_FILE_DIR:...> prefix
# on Windows. Build the linked targets but install only our helper and licenses.
set_property(DIRECTORY "${transcribe_cpp_SOURCE_DIR}" PROPERTY EXCLUDE_FROM_ALL TRUE)
# Upstream assumes a standalone build for its public header path.
target_include_directories(transcribe PUBLIC "${transcribe_cpp_SOURCE_DIR}/include")

add_executable(pomodoist_gguf main.cc)
target_compile_features(pomodoist_gguf PRIVATE cxx_std_17)
target_link_libraries(pomodoist_gguf PRIVATE transcribe)
if(APPLE)
  enable_language(OBJCXX)
  target_sources(pomodoist_gguf PRIVATE bookmark.mm)
  target_link_libraries(pomodoist_gguf PRIVATE "-framework Foundation")
endif()

# Windows Flutter uses a generator expression for the runner output folder.
# Pass it directly to install() so CMake expands it for each configuration.
set(helper_destination ".")
set(license_destination "data/licenses/transcribe.cpp")
if(WIN32 AND DEFINED INSTALL_BUNDLE_LIB_DIR)
  set(helper_destination "${INSTALL_BUNDLE_LIB_DIR}")
  set(license_destination "${INSTALL_BUNDLE_DATA_DIR}/licenses/transcribe.cpp")
endif()
install(TARGETS pomodoist_gguf RUNTIME DESTINATION "${helper_destination}" COMPONENT Runtime)
install(FILES "${transcribe_cpp_SOURCE_DIR}/LICENSE"
              "${transcribe_cpp_SOURCE_DIR}/THIRD-PARTY-LICENSES.md"
        DESTINATION "${license_destination}" COMPONENT Runtime)
