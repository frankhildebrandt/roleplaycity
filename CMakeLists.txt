cmake_minimum_required(VERSION 3.26)
project(RoleplayCity VERSION 0.1.0 LANGUAGES C CXX)

if(APPLE)
    enable_language(OBJC OBJCXX)
endif()
include(cmake/dependencies.cmake)

add_executable(roleplaycity
    native/main.cpp
    native/process.cpp
    native/storage.cpp
    native/transport.cpp
    native/audio/codec.cpp
    native/audio/device.cpp
    native/graphics/window.cpp
    native/graphics/overlay.cpp
    native/graphics/geometry.cpp
    native/graphics/objects.cpp
    native/graphics/rig.cpp
    native/graphics/skin_mesh.cpp
    native/graphics/renderer.cpp
)
target_compile_features(roleplaycity PRIVATE cxx_std_20)
target_compile_definitions(roleplaycity PRIVATE
    SOL_ALL_SAFETIES_ON=1
    SOL_EXCEPTIONS_SAFE_PROPAGATION=0
    SOL_LUAJIT=1
    RPC_EXECUTABLE="$<TARGET_FILE_NAME:roleplaycity>"
)
target_include_directories(roleplaycity BEFORE PRIVATE native "${luajit_include}")
target_include_directories(roleplaycity SYSTEM PRIVATE
    "${opus_include}" "${enet_SOURCE_DIR}/include" "${sol2_SOURCE_DIR}/include"
)
target_link_libraries(roleplaycity PRIVATE
    raylib enet SDL3::SDL3 "${luajit_library}" "${opus_library}"
)
if(WIN32)
    target_compile_definitions(roleplaycity PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
    target_link_libraries(roleplaycity PRIVATE ws2_32 winmm)
endif()
if(MSVC)
    target_compile_options(roleplaycity PRIVATE /W4 /utf-8 /bigobj /permissive-)
else()
    target_compile_options(roleplaycity PRIVATE -Wall -Wextra -Wpedantic)
endif()
if(APPLE)
    target_sources(roleplaycity PRIVATE native/audio/permission.mm)
    target_link_libraries(roleplaycity PRIVATE "-framework AVFoundation" "-framework Foundation")
    set(plist "${CMAKE_CURRENT_SOURCE_DIR}/native/Info.plist")
    target_link_options(roleplaycity PRIVATE "LINKER:-sectcreate,__TEXT,__info_plist,${plist}")
    set_property(TARGET roleplaycity APPEND PROPERTY LINK_DEPENDS "${plist}")
endif()

enable_testing()
foreach(suite world seating streaming island island_map objects cafe workshop
              venues environment station autohaus kneipe krankenhaus motel polizei restaurant shop
              protocol controls identity editor motion audio network contacts phone capacity)
    add_test(NAME ${suite} COMMAND roleplaycity test ${suite})
    set_tests_properties(${suite} PROPERTIES TIMEOUT 20 WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
endforeach()
set_tests_properties(audio PROPERTIES ENVIRONMENT "SDL_AUDIO_DRIVER=dummy")
