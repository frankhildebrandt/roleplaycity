include(FetchContent)
if(APPLE)
    list(APPEND CMAKE_PREFIX_PATH "/opt/homebrew" "/opt/homebrew/opt/sdl3"
         "/opt/homebrew/opt/luajit" "/opt/homebrew/opt/opus")
endif()
find_package(SDL3 3.2 CONFIG REQUIRED)
find_path(luajit_include luajit.h PATH_SUFFIXES luajit-2.1 luajit REQUIRED)
find_library(luajit_library NAMES luajit-5.1 luajit lua51 REQUIRED)
find_path(opus_include opus.h PATH_SUFFIXES opus REQUIRED)
find_library(opus_library NAMES opus REQUIRED)

set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(CUSTOMIZE_BUILD ON CACHE BOOL "" FORCE)
set(SUPPORT_MODULE_RAUDIO OFF CACHE BOOL "" FORCE)
set(USE_AUDIO OFF CACHE BOOL "" FORCE)
set(CMAKE_POLICY_VERSION_MINIMUM 3.5)

FetchContent_Declare(raylib
    URL https://codeload.github.com/raysan5/raylib/tar.gz/refs/tags/6.0
    URL_HASH SHA256=2b3ee1e2120c7a0796b33062c7e9a694dd8a8caa56a96319ac8c8ecf54a90d0b
    DOWNLOAD_DIR "${CMAKE_BINARY_DIR}/downloads" DOWNLOAD_NAME raylib-6.0.tar.gz
)
FetchContent_Declare(enet
    URL https://codeload.github.com/lsalzman/enet/tar.gz/refs/tags/v1.3.18
    URL_HASH SHA256=28603c895f9ed24a846478180ee72c7376b39b4bb1287b73877e5eae7d96b0dd
    DOWNLOAD_DIR "${CMAKE_BINARY_DIR}/downloads" DOWNLOAD_NAME enet-1.3.18.tar.gz
)
FetchContent_Declare(sol2
    URL https://codeload.github.com/ThePhD/sol2/tar.gz/refs/tags/v3.5.0
    URL_HASH SHA256=86c0f6d2836b184a250fc2907091c076bf53c9603dd291eaebade36cc342e13c
    DOWNLOAD_DIR "${CMAKE_BINARY_DIR}/downloads" DOWNLOAD_NAME sol2-3.5.0.tar.gz
    SOURCE_SUBDIR include
)
FetchContent_MakeAvailable(raylib enet sol2)

set_property(TARGET raylib PROPERTY SYSTEM TRUE)
