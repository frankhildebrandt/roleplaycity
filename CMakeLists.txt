cmake_minimum_required(VERSION 3.26)
project(RoleplayCity VERSION 0.1.0 LANGUAGES C CXX)

option(RPC_SERVER_ONLY "Build the headless game server without desktop dependencies" OFF)
if(MSVC AND VCPKG_TARGET_TRIPLET MATCHES "-windows-static$")
    set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
endif()
if(APPLE AND NOT RPC_SERVER_ONLY)
    enable_language(OBJC OBJCXX)
endif()
include(cmake/dependencies.cmake)

add_library(rpc-runtime STATIC
    native/transport.cpp
    native/audio/codec.cpp
)
target_compile_features(rpc-runtime PUBLIC cxx_std_20)
target_compile_definitions(rpc-runtime PUBLIC
    SOL_ALL_SAFETIES_ON=1
    SOL_EXCEPTIONS_SAFE_PROPAGATION=0
    SOL_LUAJIT=1
)
target_include_directories(rpc-runtime BEFORE PUBLIC native "${luajit_include}")
target_include_directories(rpc-runtime SYSTEM PUBLIC
    "${opus_include}" "${enet_SOURCE_DIR}/include" "${sol2_SOURCE_DIR}/include"
)
target_link_libraries(rpc-runtime PUBLIC enet ${LUAJIT_LIBRARY} "${opus_library}")
include(cmake/physics.cmake)
if(WIN32)
    target_compile_definitions(rpc-runtime PUBLIC NOMINMAX WIN32_LEAN_AND_MEAN)
    target_link_libraries(rpc-runtime PUBLIC ws2_32 winmm)
endif()
if(MSVC)
    target_compile_options(rpc-runtime PUBLIC /W4 /utf-8 /bigobj /permissive-)
else()
    target_compile_options(rpc-runtime PUBLIC -Wall -Wextra -Wpedantic)
endif()

add_executable(roleplaycity-server native/main.cpp)
target_compile_definitions(roleplaycity-server PRIVATE RPC_DEDICATED)
target_link_libraries(roleplaycity-server PRIVATE rpc-runtime)

enable_testing()
foreach(suite protocol network capacity profiles archive economy business photos smartphone life partners rigid synchrony sync.resume tattoos housing)
    add_test(NAME server-${suite} COMMAND roleplaycity-server test ${suite})
    set_tests_properties(server-${suite} PROPERTIES TIMEOUT 20 WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
endforeach()
set(test_records "${CMAKE_BINARY_DIR}/test-admissions")
file(MAKE_DIRECTORY "${test_records}")
add_test(NAME server-admissions COMMAND roleplaycity-server test admissions "${test_records}")
set_tests_properties(server-admissions PROPERTIES TIMEOUT 20 WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
                     ENVIRONMENT "RPC_ADMISSIONS=${test_records}")
if(RPC_SERVER_ONLY)
    return()
endif()

add_executable(torso-shape-test tests/torso_shape.cpp)
target_compile_features(torso-shape-test PRIVATE cxx_std_20)
target_include_directories(torso-shape-test PRIVATE native)
add_test(NAME torso-shape COMMAND torso-shape-test)

add_executable(figure-shape-test tests/figure_shape.cpp)
target_compile_features(figure-shape-test PRIVATE cxx_std_20)
target_include_directories(figure-shape-test PRIVATE native)
add_test(NAME figure-shape COMMAND figure-shape-test)

add_executable(shirt-fit-test tests/shirt_fit.cpp)
target_compile_features(shirt-fit-test PRIVATE cxx_std_20)
target_include_directories(shirt-fit-test PRIVATE native)
add_test(NAME shirt-fit COMMAND shirt-fit-test)

add_executable(grid-indices-test tests/grid_indices.cpp)
target_compile_features(grid-indices-test PRIVATE cxx_std_20)
target_include_directories(grid-indices-test PRIVATE native)
add_test(NAME grid-indices COMMAND grid-indices-test)

add_executable(smooth-test tests/smooth.cpp)
target_compile_features(smooth-test PRIVATE cxx_std_20)
target_include_directories(smooth-test PRIVATE native)
target_link_libraries(smooth-test PRIVATE raylib)
add_test(NAME smooth COMMAND smooth-test)

add_executable(projection-test tests/projection.cpp)
target_compile_features(projection-test PRIVATE cxx_std_20)
target_include_directories(projection-test PRIVATE native)
target_link_libraries(projection-test PRIVATE raylib)
add_test(NAME projection COMMAND projection-test)

add_executable(photo-codec-test tests/photos/codec.cpp native/graphics/photo_codec.cpp)
target_compile_features(photo-codec-test PRIVATE cxx_std_20)
target_include_directories(photo-codec-test PRIVATE native)
target_link_libraries(photo-codec-test PRIVATE raylib)
add_test(NAME photo-codec COMMAND photo-codec-test)

add_executable(roleplaycity
    native/main.cpp
    native/process.cpp
    native/storage.cpp
    native/audio/device.cpp
    native/audio/effects.cpp
    native/graphics/geometry.cpp
    native/graphics/photo_codec.cpp
    native/graphics/photo.cpp
    native/graphics/plants.cpp
    native/graphics/objects.cpp
    native/graphics/draw_list.cpp
    native/graphics/lamp_grid.cpp
    native/graphics/lamp_shadows.cpp
    native/graphics/lamps.cpp
    native/graphics/rig.cpp
    native/graphics/tattoos.cpp
    native/graphics/ink_mesh.cpp
    native/graphics/ink_pick.cpp
    native/graphics/ink_canvas.cpp
    native/graphics/ink_loader.cpp
    native/graphics/skin_mesh.cpp
)
include(cmake/renderer.cmake)
target_compile_definitions(roleplaycity PRIVATE RPC_EXECUTABLE="$<TARGET_FILE_NAME:roleplaycity>")
find_package(Threads REQUIRED)
target_link_libraries(roleplaycity PRIVATE rpc-runtime raylib SDL3::SDL3 Threads::Threads)
if(APPLE)
    target_sources(roleplaycity PRIVATE native/audio/permission.mm)
    target_link_libraries(roleplaycity PRIVATE "-framework AVFoundation" "-framework Foundation")
    set(plist "${CMAKE_CURRENT_SOURCE_DIR}/native/Info.plist")
    target_link_options(roleplaycity PRIVATE "LINKER:-sectcreate,__TEXT,__info_plist,${plist}")
    set_property(TARGET roleplaycity APPEND PROPERTY LINK_DEPENDS "${plist}")
endif()

include(cmake/launcher.cmake)

foreach(suite world seating streaming island streets vehicle_route districts plazas island_map objects cafe workshop
              venues environment station autohaus kneipe krankenhaus motel polizei restaurant shop
              protocol controls identity editor motion steering animation_turns idle playback audio sound network contacts phone capacity
              look lookout activation corners nature materials facades visibility accessories cosmetics doors profiles archive economy business photos smartphone life
              baudi_haus baudi_hof baudi_markt mode_haus mode_salon friseur characters settings hair hair_picker beards
              hair_motion prop_catalog gestures partners
              avenue_crowns sea gardens alleys
              neighbours collection footwear
              outfit_layers separates wardrobe_fit
              stege swimwear
              mascots skirts belts armwear headwear eyewear nightlife tops_night bottoms_night
              dresses stockings stockings_wardrobe fabrics underwear tops costumes bottoms coats coat_closure
              windows coastline traces inselgut moewenhof eigenheim lotsenreihe gaengeviertel
              lichtflut speicher
              plant_cache
              tattoo_studios
              tattoos
              duty housing
              movable duty_rooms duty_looks permissions
              touring utility transit convertibles cycles rider rider_transition custom_wheels garage
              rest vehicles passengers interactions occupants ragdoll dynamics replication)
    add_test(NAME ${suite} COMMAND roleplaycity test ${suite})
    set_tests_properties(${suite} PROPERTIES TIMEOUT 20 WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
endforeach()
set_tests_properties(baudi_haus baudi_hof baudi_markt mode_haus mode_salon friseur
                     PROPERTIES TIMEOUT 150)
set_tests_properties(coastline traces stege inselgut gardens alleys PROPERTIES TIMEOUT 90)
set_tests_properties(footwear PROPERTIES TIMEOUT 240)
set_tests_properties(headwear skirts belts tops bottoms dresses stockings costumes PROPERTIES TIMEOUT 90)
set_tests_properties(audio sound PROPERTIES ENVIRONMENT "SDL_AUDIO_DRIVER=dummy")
