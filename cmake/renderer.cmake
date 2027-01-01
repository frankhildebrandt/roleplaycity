option(RPC_OPENGL_REFERENCE "Build the reference OpenGL renderer instead of SDL GPU" OFF)
if(RPC_OPENGL_REFERENCE)
    target_sources(roleplaycity PRIVATE
        native/graphics/window.cpp
        native/graphics/overlay.cpp
        native/graphics/materials.cpp
        native/graphics/noise.cpp
        native/graphics/skylight.cpp
        native/graphics/renderer.cpp
    )
else()
    target_compile_definitions(roleplaycity PRIVATE RPC_GPU)
    add_test(NAME gpu-driver COMMAND roleplaycity check3d driver)
    set_tests_properties(gpu-driver PROPERTIES LABELS core TIMEOUT ${suite_timeout} WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
    if(APPLE)
        option(RPC_TEST_VULKAN "Exercise the Vulkan renderer with MoltenVK on macOS" OFF)
        if(RPC_TEST_VULKAN)
            target_compile_definitions(roleplaycity PRIVATE RPC_TEST_VULKAN)
        endif()
    endif()
    target_sources(roleplaycity PRIVATE
        native/gpu/canvas.cpp
        native/gpu/display.cpp
        native/gpu/billows.cpp
        native/gpu/bloom.cpp
        native/gpu/bokeh.cpp
        native/gpu/bounce.cpp
        native/gpu/darkroom.cpp
        native/gpu/echo.cpp
        native/gpu/film.cpp
        native/gpu/iris.cpp
        native/gpu/shafts.cpp
        native/gpu/skyline.cpp
        native/gpu/steam.cpp
        native/gpu/tracks.cpp
        native/gpu/stamp_maps.cpp
        native/gpu/chipped.cpp
        native/gpu/lawn.cpp
        native/graphics/lawn_patches.cpp
        native/gpu/portraits.cpp
        native/gpu/sunrays.cpp
        native/gpu/occlusion.cpp
        native/graphics/noise.cpp
        native/gpu/gamepad.cpp
        native/gpu/input.cpp
        native/gpu/lamp.cpp
        native/gpu/materials.cpp
        native/gpu/mesh.cpp
        native/gpu/mesh_upload.cpp
        native/gpu/overlay.cpp
        native/gpu/paint.cpp
        native/gpu/pipelines.cpp
        native/gpu/postprocess.cpp
        native/gpu/shader.cpp
        native/gpu/shadows.cpp
        native/gpu/skylight.cpp
        native/gpu/slice_planes.cpp
        native/gpu/window_light.cpp
        native/gpu/neon_light.cpp
        native/graphics/layers.cpp
        native/graphics/lit_windows.cpp
        native/graphics/neon.cpp
        native/gpu/high_range.cpp
        native/gpu/swapchain.cpp
        native/gpu/typeface.cpp
        native/gpu/targets.cpp
        native/gpu/recorder.cpp
        native/gpu/repertoire.cpp
        native/gpu/rangefinder.cpp
        native/gpu/screen_pass.cpp
        native/gpu/smaa.cpp
        native/gpu/temporal.cpp
        native/gpu/trails.cpp
        native/gpu/troupe.cpp
        native/gpu/samplers.cpp
        native/gpu/renderer.cpp
    )
endif()
