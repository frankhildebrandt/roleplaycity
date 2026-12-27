#include "window_format.hpp"

#define GL_SILENCE_DEPRECATION
#import <AppKit/AppKit.h>

namespace {
// Mirror the accelerated core-profile framebuffer that GLFW requests from NSGL.
bool available(bool multisample) {
    const NSOpenGLPixelFormatAttribute attributes[] = {
        NSOpenGLPFAAccelerated,
        NSOpenGLPFAClosestPolicy,
        NSOpenGLPFAOpenGLProfile,
        NSOpenGLProfileVersion3_2Core,
        NSOpenGLPFAColorSize,
        24,
        NSOpenGLPFAAlphaSize,
        8,
        NSOpenGLPFADepthSize,
        24,
        NSOpenGLPFAStencilSize,
        8,
        NSOpenGLPFADoubleBuffer,
        NSOpenGLPFASampleBuffers,
        multisample ? 1u : 0u,
        multisample ? NSOpenGLPFASamples : 0u,
        4,
        0,
    };
    NSOpenGLPixelFormat* format = [[NSOpenGLPixelFormat alloc] initWithAttributes:attributes];
    if (!format) return false;
    [format release];
    return true;
}
} // namespace

rpc::WindowFormat rpc::windowFormat() {
    @autoreleasepool {
        if (available(true)) return WindowFormat::msaa4;
        if (available(false)) return WindowFormat::standard;
        return WindowFormat::unavailable;
    }
}
