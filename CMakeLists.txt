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

add_executable(roleplaycity-server native/main.cpp native/picture_pipe.cpp native/database.cpp)
target_compile_definitions(roleplaycity-server PRIVATE RPC_DEDICATED)
target_link_libraries(roleplaycity-server PRIVATE rpc-runtime ${CMAKE_DL_LIBS})

enable_testing()
# "ctest -L core" checks what costs players progress, access or the connection, and the mechanics everybody uses.
# Plain "ctest" is the full suite. New suites belong there unless they guard one of these.
# The label native marks compiled checks outside the core. The CI runs the full suite on Linux, and both labels everywhere.
# A time limit only ends a hanging suite. Shared runners need up to three times as long as a Mac at the desk.
set(suite_timeout 60)
set(long_suite_timeout 600)
# These suites talk over real sockets or audio devices against the clock. Nothing else runs beside them.
set(realtime_server_suites network economy combat aid fate litter sync.resume admin diving photos)
set(realtime_suites network dancing_network link economy combat aid fate litter diving phone radio intercom audio sound klint_ferry klint_homes.together)
# With RPC_TEST_DATABASE the suite database also talks to a real PostgreSQL.
foreach(suite protocol outgoing links database network capacity profiles faults fuzz_server fuzz_spots economy records combat aid fate consume handover trade slip robbery litter night_hatch police tenancy errands payphone rigid synchrony sync.resume tattoos admin influence diving packages photos closet closet_shops creations)
    add_test(NAME server-${suite} COMMAND roleplaycity-server test ${suite})
    set_tests_properties(server-${suite} PROPERTIES LABELS core TIMEOUT ${suite_timeout} WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
endforeach()
set(test_records "${CMAKE_BINARY_DIR}/test-admissions")
file(MAKE_DIRECTORY "${test_records}")
add_test(NAME server-admissions COMMAND roleplaycity-server test admissions "${test_records}")
set_tests_properties(server-admissions PROPERTIES LABELS core TIMEOUT ${suite_timeout} WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
                     ENVIRONMENT "RPC_ADMISSIONS=${test_records}")
list(TRANSFORM realtime_server_suites PREPEND server-)
set_tests_properties(${realtime_server_suites} server-admissions PROPERTIES RUN_SERIAL ON)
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

add_executable(clipping-test tests/clipping.cpp native/graphics/clipping.cpp)
target_compile_features(clipping-test PRIVATE cxx_std_20)
target_include_directories(clipping-test PRIVATE native)
target_link_libraries(clipping-test PRIVATE raylib)
add_test(NAME clipping COMMAND clipping-test)

add_executable(head-field-test tests/head_field.cpp native/graphics/head_field.cpp)
target_compile_features(head-field-test PRIVATE cxx_std_20)
target_include_directories(head-field-test PRIVATE native)
add_test(NAME head-field COMMAND head-field-test)

add_executable(grid-indices-test tests/grid_indices.cpp)
target_compile_features(grid-indices-test PRIVATE cxx_std_20)
target_include_directories(grid-indices-test PRIVATE native)
add_test(NAME grid-indices COMMAND grid-indices-test)

add_executable(smooth-test tests/smooth.cpp)
target_compile_features(smooth-test PRIVATE cxx_std_20)
target_include_directories(smooth-test PRIVATE native)
target_link_libraries(smooth-test PRIVATE raylib)
add_test(NAME smooth COMMAND smooth-test)

add_executable(geometry-stamp-test tests/geometry_stamp.cpp native/graphics/geometry.cpp
    native/graphics/head_field.cpp native/graphics/plants.cpp native/graphics/layers.cpp)
target_link_libraries(geometry-stamp-test PRIVATE rpc-runtime raylib)
add_test(NAME geometry-stamp COMMAND geometry-stamp-test)
set_tests_properties(geometry-stamp PROPERTIES WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")

find_package(Threads REQUIRED)
# Walk the island without a window and list the faces that flicker or cut each other, see docs/ueberlappungen.md.
add_executable(overlap-scan tests/overlaps/main.cpp tests/overlaps/scan.cpp native/graphics/geometry.cpp
    native/graphics/head_field.cpp native/graphics/plants.cpp native/graphics/layers.cpp)
target_link_libraries(overlap-scan PRIVATE rpc-runtime raylib Threads::Threads)
add_test(NAME overlap-scan COMMAND overlap-scan check)
set_tests_properties(overlap-scan PROPERTIES WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")

add_executable(glazing-test tests/glazing.cpp)
target_compile_features(glazing-test PRIVATE cxx_std_20)
target_include_directories(glazing-test PRIVATE native)
target_link_libraries(glazing-test PRIVATE raylib)
add_test(NAME thin-glass COMMAND glazing-test)

add_executable(projection-test tests/projection.cpp)
target_compile_features(projection-test PRIVATE cxx_std_20)
target_include_directories(projection-test PRIVATE native)
target_link_libraries(projection-test PRIVATE raylib)
add_test(NAME projection COMMAND projection-test)

add_executable(textile-test tests/textile.cpp native/graphics/noise.cpp)
target_compile_features(textile-test PRIVATE cxx_std_20)
target_include_directories(textile-test PRIVATE native)
# Only the noise itself, without the texture of the OpenGL renderer.
target_compile_definitions(textile-test PRIVATE RPC_GPU)
add_test(NAME textile COMMAND textile-test)

# Exercise the CPU lamp lists without creating a graphics device.
add_executable(lamp-grid-test tests/lamp_grid.cpp native/graphics/lamp_grid.cpp)
target_compile_features(lamp-grid-test PRIVATE cxx_std_20)
target_include_directories(lamp-grid-test PRIVATE native)
target_compile_definitions(lamp-grid-test PRIVATE RPC_GPU)
target_link_libraries(lamp-grid-test PRIVATE raylib)
add_test(NAME lamp_grid COMMAND lamp-grid-test)

add_executable(lamps-test tests/lamps.cpp native/graphics/lamps.cpp
    native/graphics/lamp_grid.cpp native/graphics/lamp_shadows.cpp native/graphics/mover_lamps.cpp)
target_compile_features(lamps-test PRIVATE cxx_std_20)
target_include_directories(lamps-test PRIVATE native)
target_compile_definitions(lamps-test PRIVATE RPC_GPU)
target_link_libraries(lamps-test PRIVATE raylib SDL3::SDL3)
add_test(NAME lamps COMMAND lamps-test)

# The shader fixture uses Clang's vector swizzles.
if(CMAKE_CXX_COMPILER_ID MATCHES "^(AppleClang|Clang)$")
    add_executable(lamp-shadow-edges-test tests/lamp_shadow_edges.cpp)
    target_compile_features(lamp-shadow-edges-test PRIVATE cxx_std_20)
    add_test(NAME lamp_shadow_edges COMMAND lamp-shadow-edges-test)
endif()

add_library(rpc-cloth STATIC
    native/graphics/cloth/disk.cpp
    native/graphics/cloth/workshop.cpp
    native/graphics/cloth/block.cpp
    native/graphics/cloth/cache.cpp
    native/graphics/cloth/design.cpp
    native/graphics/cloth/draft.cpp
    native/graphics/cloth/edges.cpp
    native/graphics/cloth/mesh.cpp
    native/graphics/cloth/panels.cpp
    native/graphics/cloth/refine.cpp
    native/graphics/cloth/waist.cpp
)
target_compile_features(rpc-cloth PUBLIC cxx_std_20)
if(NOT MSVC)
    target_compile_options(rpc-cloth PRIVATE -ffp-contract=off)
endif()
target_link_libraries(rpc-cloth PRIVATE raylib rpc-runtime Threads::Threads)

add_executable(body-lod-test tests/body_lod.cpp native/graphics/body_lod.cpp native/graphics/outfit_lod.cpp
    native/graphics/rig_file.cpp)
target_link_libraries(body-lod-test PRIVATE rpc-runtime raylib Threads::Threads)
add_test(NAME body-lod COMMAND body-lod-test)
set_tests_properties(body-lod PROPERTIES WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")

add_executable(crop-test tests/crop.cpp)
target_link_libraries(crop-test PRIVATE rpc-cloth rpc-runtime raylib)
add_test(NAME crop COMMAND crop-test)
set_tests_properties(crop PROPERTIES WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")

add_executable(photo-samples-test tests/photo_samples.cpp native/photo/samples.cpp)
target_link_libraries(photo-samples-test PRIVATE rpc-runtime)
add_test(NAME photo-samples COMMAND photo-samples-test)

add_executable(photo-develop-test tests/photo_develop.cpp native/photo/develop.cpp)
target_link_libraries(photo-develop-test PRIVATE rpc-runtime raylib Threads::Threads)
add_test(NAME photo-develop COMMAND photo-develop-test)

add_executable(roleplaycity
    native/main.cpp
    native/links.cpp
    native/process.cpp
    native/storage.cpp
    native/photo/album.cpp
    native/photo/darkroom.cpp
    native/photo/develop.cpp
    native/photo/encode.cpp
    native/photo/samples.cpp
    native/audio/device.cpp
    native/audio/binaural.cpp
    native/audio/tone.cpp
    native/audio/effects.cpp
    native/graphics/geometry.cpp
    native/graphics/head_field.cpp
    native/graphics/plants.cpp
    native/graphics/objects.cpp
    native/graphics/draw_list.cpp
    native/graphics/lamp_grid.cpp
    native/graphics/lamp_shadows.cpp
    native/graphics/lamps.cpp
    native/graphics/mover_lamps.cpp
    native/graphics/cloth/binding.cpp
    native/graphics/rig.cpp
    native/graphics/rig_file.cpp
    native/graphics/creases.cpp
    native/graphics/tattoos.cpp
    native/graphics/ink_mesh.cpp
    native/graphics/ink_pick.cpp
    native/graphics/clipping.cpp
    native/graphics/ink_canvas.cpp
    native/graphics/ink_loader.cpp
    native/graphics/applique.cpp
    native/graphics/sheer_map.cpp
    native/graphics/skin_mesh.cpp
    native/graphics/body_lod.cpp
    native/graphics/outfit_lod.cpp
    native/graphics/body_hair.cpp
    native/graphics/girth.cpp
)
include(cmake/renderer.cmake)
target_compile_definitions(roleplaycity PRIVATE RPC_EXECUTABLE="$<TARGET_FILE_NAME:roleplaycity>")
target_link_libraries(roleplaycity PRIVATE rpc-cloth rpc-runtime raylib SDL3::SDL3 Threads::Threads)
if(APPLE)
    target_sources(roleplaycity PRIVATE native/audio/permission.mm)
    target_link_libraries(roleplaycity PRIVATE "-framework AVFoundation" "-framework Foundation")
    set(plist "${CMAKE_CURRENT_SOURCE_DIR}/native/Info.plist")
    target_link_options(roleplaycity PRIVATE "LINKER:-sectcreate,__TEXT,__info_plist,${plist}")
    set_property(TARGET roleplaycity APPEND PROPERTY LINK_DEPENDS "${plist}")
endif()

include(cmake/launcher.cmake)

foreach(suite car_keys climbing hair_rest klint_entrances klint_hospital_staff klint_townhall klint_gateway klint_homes.flanks klint_homes.landings stairs_walk
              world seating streaming island klint klint_beach klint_tides klint_saltlight klint_saltlight_rest klint_saltlight_login klint_ferry klint_airport streets vehicle_route districts plazas island_map objects cafe workshop packages photos photo_optics photo_controls photo_filters
              klint_apron klint_truss klint_detail_budget klint_cladding klint_skyline klint_eaves klint_roofs klint_downpipes klint_fire_escapes klint_loading klint_homes.fronts klint_homes.plates klint_homes.gutters klint_homes.corners klint_homes.frames klint_collision klint_homes.spacious klint_homes.skin klint_homes.yielding glide camera_room slopes street_lights
              venues environment winter fronts moods night station autohaus kneipe kneipe_tresen kneipe_pils krankenhaus motel polizei restaurant shop
              protocol outgoing numbers controls identity face editor motion steering animation_turns gait_shoes idle playback audio sound footsteps network link database launch contacts airshare messages mail boards records loudspeaker phone payphone capacity
              look lookout activation corners nature lawn forest_floor drift marks wake trample wading heat fountains runoff materials facades visibility glazing accessories jewellery cosmetics doors profiles faults fuzz_client economy
              cape
              baudi_haus baudi_hof baudi_markt baudi_fracht baudi_loescher mode_haus mode_salon friseur characters settings crash_report hair hair_picker beards body_hair
              hair_motion wetness prop_catalog gestures gesture_switches gesture_hitch dances dance_weight dancing dancing_network pole_dance
              avenue_crowns sea swell gardens alleys influence combat aid fate consume handover trade slip robbery litter night_hatch police summer
              neighbours closet closet_shops zones collection klint_fashion klint_outer cloth_choice
              outfit_layers separates wardrobe_fit arrivals skin_photos workwear
              stege swimwear diving
              mascots skirts crossing postures postures_motion postures_lying postures_dance belts harness gear gear_poses armwear headwear masks eyewear nightlife tops_night bottoms_night
              dresses stockings stockings_wardrobe fabrics underwear tops costumes bottoms coats coat_closure
              windows coastline traces vertex_paint inselgut moewenhof eigenheim lotsenreihe gaengeviertel
              lichtflut speicher waescherei pizzeria zweitfaden lindwurm
              stories fishery asphalt woodland docks
              plant_cache planter flower_boxes rooted_beds window_boxes street_beds
              marsh
              klint_homes.stock klint_homes.living klint_homes.together klint_homes.fitted klint_homes.estate klint_homes.pictures klint_homes.hangings klint_homes.understair klint_homes.dressing klint_homes.studios
              klint_homes.walk_slate klint_homes.walk_ashbank klint_homes.walk_mills klint_homes.walk_uptown
              tattoo_studios
              tattoos
              duty
              movable duty_rooms duty_looks permissions admin.ui
              utility transit transit_hull convertibles cycles rider rider_transition custom_wheels garage tuning_setting tuning_shop jobs memberships payroll business treasury.ledger treasury.rates treasury.sources treasury.ui
              vehicle_power suspension coachwork makers blocks vehicle_damage instruments stations
              maintenance
              drivetrain
              grime
              wipers
              blinkers
              errands ownership car_sale tenancy tenancy_flats storage berth transfer impound
              roles
              kaje
              creations
              revier_details
              reklame
              spatial muffling radio intercom
              herrenkontor nordsteg sielkante docklauf backbord kaizeug salzgold herren
              labor
              rest vehicles vehicle_dynamics brittle parked_cycles cycle_stands vehicle_chase vehicle_rollover passengers car_doors gamepad pause tuning_parts forecast interactions occupants ragdoll dynamics replication)
    add_test(NAME ${suite} COMMAND roleplaycity test ${suite})
    set_tests_properties(${suite} PROPERTIES TIMEOUT ${suite_timeout} WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
endforeach()
add_test(NAME textile_lua COMMAND roleplaycity test textile)
set_tests_properties(textile_lua PROPERTIES TIMEOUT ${suite_timeout} WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
set_tests_properties(baudi_haus baudi_hof baudi_markt mode_haus mode_salon friseur tops
                     klint_homes.walk_slate klint_homes.walk_ashbank klint_homes.walk_mills klint_homes.walk_uptown
                     klint klint_skyline klint_saltlight_login klint_saltlight_rest klint_downpipes police server-fuzz_spots
                     doors coastline traces stege inselgut gardens alleys motel
                     headwear skirts belts bottoms dresses stockings costumes underwear coats tattoos motion dances gestures gesture_switches
                     pole_dance postures_dance klint_homes.dressing klint_homes.estate coachwork
                     PROPERTIES TIMEOUT ${long_suite_timeout})
set_tests_properties(${realtime_suites} PROPERTIES RUN_SERIAL ON)
# Isolate the club probes that replace the native rigs or input globals.
find_program(luajit_executable NAMES luajit luajit-2.1)
if(luajit_executable)
    foreach(test IN ITEMS klint_club_staff klint_club_passes klint_club_prompt)
        add_test(NAME ${test} COMMAND "${luajit_executable}" tests/${test}.lua)
        set_tests_properties(${test} PROPERTIES TIMEOUT ${suite_timeout} WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
    endforeach()
endif()

# Check the installed model when the optional asset tools are available.
find_package(Python3 3.11 QUIET COMPONENTS Interpreter)
if(Python3_Interpreter_FOUND)
    execute_process(COMMAND "${Python3_EXECUTABLE}" -B -c "import greenware, numpy, PIL"
                    RESULT_VARIABLE baudi_tools ERROR_QUIET)
    if(baudi_tools EQUAL 0)
        add_test(NAME baudi_loescher_asset COMMAND "${Python3_EXECUTABLE}" -B examples/baudi/haus/test_loescher.py)
        set_tests_properties(baudi_loescher_asset PROPERTIES WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
    endif()
endif()

foreach(body 1 2)
    foreach(part RANGE 1 6)
        add_test(NAME footwear-heels-${body}-${part} COMMAND roleplaycity test footwear heels ${body} ${part} 6)
        list(APPEND footwear_suites footwear-heels-${body}-${part})
    endforeach()
    add_test(NAME footwear-wardrobe-${body} COMMAND roleplaycity test footwear wardrobe ${body})
    list(APPEND footwear_suites footwear-wardrobe-${body})
endforeach()
# Start the longest suites first, otherwise they leave the other cores idle at the end.
set_tests_properties(${footwear_suites}
                     PROPERTIES COST 100 TIMEOUT ${long_suite_timeout} WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
set(native_suites torso-shape figure-shape shirt-fit clipping head-field textile lamp_grid lamps body-lod crop photo-samples photo-develop)
if(TARGET lamp-shadow-edges-test)
    list(APPEND native_suites lamp_shadow_edges)
endif()
set_tests_properties(${native_suites} PROPERTIES LABELS native)
set_tests_properties(audio sound footsteps PROPERTIES ENVIRONMENT "SDL_AUDIO_DRIVER=dummy")
set_tests_properties(
    # World and arrivals
    world seating streaming island island_map objects venues klint_airport klint_homes.stock doors environment
    # Controls, voice and interface
    controls steering playback audio activation spatial muffling radio intercom launch contacts airshare messages mail boards records loudspeaker phone payphone settings editor admin.ui
    # Characters, saved outfits and permissions
    characters identity collection hair jewellery separates outfit_layers permissions duty creations
    # Vehicles
    vehicles vehicle_power vehicle_damage suspension drivetrain garage tuning_shop jobs memberships payroll business treasury.ledger treasury.rates treasury.sources treasury.ui maintenance errands
    # Shared physics and occupancy
    replication dynamics occupants movable rest
    # Renderer contracts and launcher
    visibility materials grid-indices smooth geometry-stamp thin-glass projection launcher
    PROPERTIES LABELS core)
