#include "mac_headroom.hpp"

#include <SDL3/SDL_properties.h>
#import <AppKit/AppKit.h>

// The current value stays at 1 until something shows light beyond white, so start with what the screen promises.
float rpc::gpu::macHeadroom(SDL_Window* window) {
    @autoreleasepool {
        auto* native = (__bridge NSWindow*)SDL_GetPointerProperty(SDL_GetWindowProperties(window),
                                                                  SDL_PROP_WINDOW_COCOA_WINDOW_POINTER, nullptr);
        NSScreen* screen = native.screen;
        if (!screen) return 1;
        const auto now = screen.maximumExtendedDynamicRangeColorComponentValue;
        return float(now > 1 ? now : screen.maximumPotentialExtendedDynamicRangeColorComponentValue);
    }
}
