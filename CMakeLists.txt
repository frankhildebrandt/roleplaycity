cmake_minimum_required(VERSION 3.26)
project(RoleplayCity VERSION 0.1.0 LANGUAGES C CXX)

include(cmake/dependencies.cmake)

add_executable(roleplaycity
    native/main.cpp
    native/transport.cpp
    native/audio/codec.cpp
    native/audio/device.cpp
    native/graphics/window.cpp
    native/graphics/overlay.cpp
    native/graphics/geometry.cpp
    native/graphics/renderer.cpp
)
target_compile_features(roleplaycity PRIVATE cxx_std_20)
target_compile_definitions(roleplaycity PRIVATE
    SOL_ALL_SAFETIES_ON=1
    SOL_EXCEPTIONS_SAFE_PROPAGATION=0
    SOL_LUAJIT=1
    RPC_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
)
target_include_directories(roleplaycity BEFORE PRIVATE native "${luajit_include}")
target_include_directories(roleplaycity SYSTEM PRIVATE
    "${opus_include}" "${enet_SOURCE_DIR}/include" "${sol2_SOURCE_DIR}/include"
)
target_link_libraries(roleplaycity PRIVATE
    raylib enet SDL3::SDL3 "${luajit_library}" "${opus_library}"
)
if(WIN32)
    target_link_libraries(roleplaycity PRIVATE ws2_32 winmm)
endif()
if(MSVC)
    target_compile_options(roleplaycity PRIVATE /W4 /utf-8 /bigobj /permissive-)
else()
    target_compile_options(roleplaycity PRIVATE -Wall -Wextra -Wpedantic)
endif()
if(APPLE)
    set(plist "${CMAKE_CURRENT_SOURCE_DIR}/native/Info.plist")
    target_link_options(roleplaycity PRIVATE "LINKER:-sectcreate,__TEXT,__info_plist,${plist}")
    set_property(TARGET roleplaycity APPEND PROPERTY LINK_DEPENDS "${plist}")
endif()

enable_testing()
foreach(suite world protocol audio network)
    add_test(NAME ${suite} COMMAND roleplaycity test ${suite})
    set_tests_properties(${suite} PROPERTIES TIMEOUT 20)
endforeach()
set_tests_properties(audio PROPERTIES ENVIRONMENT "SDL_AUDIO_DRIVER=dummy")
