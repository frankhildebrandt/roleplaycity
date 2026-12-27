block()
    set(BUILD_SHARED_LIBS OFF)
    set(RP3D_DOUBLE_PRECISION_ENABLED ON CACHE BOOL "" FORCE)
    FetchContent_Declare(reactphysics3d SYSTEM
        URL https://codeload.github.com/DanielChappuis/reactphysics3d/tar.gz/refs/tags/v0.10.2
        URL_HASH SHA256=95b4f3ed87cbb6515d751b4df90b5860cf62b7e03306f05340639f81e60bfb32
        DOWNLOAD_DIR "${CMAKE_BINARY_DIR}/downloads" DOWNLOAD_NAME reactphysics3d-0.10.2.tar.gz
    )
    FetchContent_MakeAvailable(reactphysics3d)
endblock()

# ReactPhysics3D 0.10.2 relies on transitive includes for std::vector and std::chrono::system_clock.
target_precompile_headers(reactphysics3d PRIVATE <chrono> <vector>)
target_sources(rpc-runtime PRIVATE native/physics/world.cpp)
target_link_libraries(rpc-runtime PRIVATE ReactPhysics3D::reactphysics3d)
