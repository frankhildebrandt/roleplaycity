include(FetchContent)
if(APPLE)
    list(APPEND CMAKE_PREFIX_PATH "/opt/homebrew" "/opt/homebrew/opt/sdl3"
         "/opt/homebrew/opt/luajit" "/opt/homebrew/opt/opus")
endif()
if(LINUX)
    option(RPC_PORTABLE "Link SDL3, LuaJIT and Opus into the programs shipped to other distributions" OFF)
    # raylib names desktop GL and X11 libraries that the SDL GPU client never calls.
    add_link_options(-Wl,--as-needed)
endif()
find_path(luajit_include luajit.h PATH_SUFFIXES luajit-2.1 luajit REQUIRED)
find_path(opus_include opus.h PATH_SUFFIXES opus REQUIRED)
set(luajit_names luajit-5.1 luajit lua51)
if(WIN32 AND VCPKG_TARGET_TRIPLET)
    # A multi-config generator may find vcpkg's debug binaries first, even for Release.
    find_package(Opus CONFIG REQUIRED)
    set(opus_library Opus::opus)
    include(SelectLibraryConfigurations)
    set(triplet_dir "${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}")
    find_library(LUAJIT_LIBRARY_RELEASE NAMES ${luajit_names} PATHS "${triplet_dir}/lib" NO_DEFAULT_PATH REQUIRED)
    find_library(LUAJIT_LIBRARY_DEBUG NAMES ${luajit_names} PATHS "${triplet_dir}/debug/lib" NO_DEFAULT_PATH)
    select_library_configurations(LUAJIT)
elseif(RPC_PORTABLE)
    find_library(LUAJIT_LIBRARY NAMES libluajit-5.1.a REQUIRED)
    find_library(opus_library NAMES libopus.a REQUIRED)
    list(APPEND LUAJIT_LIBRARY m ${CMAKE_DL_LIBS})
else()
    find_library(LUAJIT_LIBRARY NAMES ${luajit_names} REQUIRED)
    find_library(opus_library NAMES opus REQUIRED)
endif()

set(CMAKE_POLICY_VERSION_MINIMUM 3.5)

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
FetchContent_MakeAvailable(enet sol2)
if(RPC_SERVER_ONLY)
    return()
endif()

if(RPC_PORTABLE)
    # SDL loads the display, sound and Vulkan libraries of the player's system at run time.
    set(SDL_SHARED OFF CACHE BOOL "" FORCE)
    set(SDL_STATIC ON CACHE BOOL "" FORCE)
    set(SDL_TEST_LIBRARY OFF CACHE BOOL "" FORCE)
    FetchContent_Declare(sdl3 SYSTEM
        URL https://github.com/libsdl-org/SDL/releases/download/release-3.4.22/SDL3-3.4.22.tar.gz
        URL_HASH SHA256=60311d7eb782ba4db8dcf29c01c25e04071973a464a31dd96016dcdbe3ec9427
        DOWNLOAD_DIR "${CMAKE_BINARY_DIR}/downloads" DOWNLOAD_NAME sdl3-3.4.22.tar.gz
    )
    FetchContent_MakeAvailable(sdl3)
else()
    find_package(SDL3 3.2 CONFIG REQUIRED)
endif()
set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(CUSTOMIZE_BUILD ON CACHE BOOL "" FORCE)
# EndDrawing owns buffer swaps and input in the OpenGL reference client.
set(SUPPORT_CUSTOM_FRAME_CONTROL OFF CACHE BOOL "" FORCE)
set(SUPPORT_BUSY_WAIT_LOOP OFF CACHE BOOL "" FORCE)
set(SUPPORT_PARTIALBUSY_WAIT_LOOP OFF CACHE BOOL "" FORCE)
set(SUPPORT_MODULE_RAUDIO OFF CACHE BOOL "" FORCE)
set(USE_AUDIO OFF CACHE BOOL "" FORCE)
set(SUPPORT_GPU_SKINNING ON CACHE BOOL "" FORCE)
set(SUPPORT_FILEFORMAT_GLTF ON CACHE BOOL "" FORCE)
set(SUPPORT_FILEFORMAT_JPG ON CACHE BOOL "" FORCE)
FetchContent_Declare(raylib
    URL https://codeload.github.com/raysan5/raylib/tar.gz/refs/tags/6.0
    URL_HASH SHA256=2b3ee1e2120c7a0796b33062c7e9a694dd8a8caa56a96319ac8c8ecf54a90d0b
    DOWNLOAD_DIR "${CMAKE_BINARY_DIR}/downloads" DOWNLOAD_NAME raylib-6.0.tar.gz
)
FetchContent_MakeAvailable(raylib)

# stb_image requires an explicit opt-in for its ARM JPEG decoder. Keep universal builds portable.
if(APPLE AND (CMAKE_OSX_ARCHITECTURES STREQUAL "arm64" OR
              (NOT CMAKE_OSX_ARCHITECTURES AND CMAKE_SYSTEM_PROCESSOR STREQUAL "arm64")))
    target_compile_definitions(raylib PRIVATE STBI_NEON)
endif()

# GLFW skips every sleeping display on macOS. Keep the online primary display
# available so hidden render tests can create a context without waking a monitor.
if(APPLE AND TARGET glfw)
    get_target_property(glfw_sources glfw SOURCES)
    if("cocoa_monitor.m" IN_LIST glfw_sources)
        file(READ "${raylib_SOURCE_DIR}/src/external/glfw/src/cocoa_monitor.m" monitor)
        string(REPLACE "if (CGDisplayIsAsleep(displays[i]))"
            "if (CGDisplayIsAsleep(displays[i]) && displays[i] != CGMainDisplayID())"
            monitor "${monitor}")
        file(CONFIGURE OUTPUT "${CMAKE_BINARY_DIR}/cocoa_monitor.m" CONTENT "${monitor}" @ONLY)
        list(REMOVE_ITEM glfw_sources cocoa_monitor.m)
        set_property(TARGET glfw PROPERTY SOURCES ${glfw_sources} "${CMAKE_BINARY_DIR}/cocoa_monitor.m")
    endif()
endif()

set_property(TARGET raylib PROPERTY SYSTEM TRUE)
