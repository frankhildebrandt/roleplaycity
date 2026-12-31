# The static world on disk, see docs/weltcache.md. Zstandard comes without its programs, tests and install rules.
include(FetchContent)
FetchContent_Declare(zstd
    URL https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz
    URL_HASH SHA256=eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3
    DOWNLOAD_DIR "${CMAKE_BINARY_DIR}/downloads" DOWNLOAD_NAME zstd-1.5.7.tar.gz
    SOURCE_SUBDIR lib
)
FetchContent_MakeAvailable(zstd)
file(GLOB zstd_sources CONFIGURE_DEPENDS
    "${zstd_SOURCE_DIR}/lib/common/*.c"
    "${zstd_SOURCE_DIR}/lib/compress/*.c"
    "${zstd_SOURCE_DIR}/lib/decompress/*.c"
)
add_library(rpc-zstd STATIC ${zstd_sources})
target_compile_definitions(rpc-zstd PRIVATE ZSTD_DISABLE_ASM=1)
target_include_directories(rpc-zstd SYSTEM PUBLIC "${zstd_SOURCE_DIR}/lib")

# What geometry itself needs to take and repeat notes.
set(world_notes native/world/journal.cpp native/world/part.cpp native/world/shared.cpp)
target_sources(roleplaycity PRIVATE
    ${world_notes}
    native/world/bakery.cpp
    native/world/binding.cpp
    native/world/block.cpp
    native/world/files.cpp
    native/world/index.cpp
    native/world/labels.cpp
    native/world/loader.cpp
)
target_link_libraries(roleplaycity PRIVATE rpc-zstd)
