add_executable(roleplaycity-ui
    native/launcher/channel.cpp
    native/launcher/main.cpp
    native/launcher/status.cpp
    native/launcher/view.cpp
)
target_link_libraries(roleplaycity-ui PRIVATE raylib)

add_executable(launcher-tests native/launcher/tests.cpp native/launcher/status.cpp)
add_test(NAME launcher COMMAND launcher-tests)

foreach(target IN ITEMS roleplaycity-ui launcher-tests)
    target_compile_features(${target} PRIVATE cxx_std_20)
    if(MSVC)
        target_compile_options(${target} PRIVATE /W4 /utf-8 /permissive-)
    else()
        target_compile_options(${target} PRIVATE -Wall -Wextra -Wpedantic)
    endif()
endforeach()

if(APPLE)
    foreach(app IN ITEMS roleplaycity roleplaycity-ui)
        target_sources(${app} PRIVATE native/app-icons/icon.mm native/graphics/window_format.mm)
        target_link_libraries(${app} PRIVATE "-framework AppKit")
    endforeach()
elseif(WIN32)
    set_target_properties(roleplaycity-ui PROPERTIES WIN32_EXECUTABLE TRUE)
    if(MSVC)
        target_link_options(roleplaycity-ui PRIVATE /ENTRY:mainCRTStartup)
    endif()
    enable_language(RC)
    foreach(app IN ITEMS roleplaycity roleplaycity-server roleplaycity-ui)
        target_sources(${app} PRIVATE native/app-icons/RoleplayCity.rc)
        target_include_directories(${app} PRIVATE native/app-icons)
    endforeach()
endif()
