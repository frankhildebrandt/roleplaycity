#include "mac_canvas.hpp"

#include <algorithm>
#include <cmath>

@interface RPCPanel : NSView
- (BOOL)updatePanel;
- (void)setCanvas:(launcher::MacCanvas*)canvas;
@end

@implementation RPCPanel {
    launcher::Panel panel;
    launcher::MacCanvas* painter;
}

- (BOOL)isFlipped {
    return YES;
}
- (BOOL)acceptsFirstResponder {
    return YES;
}
- (void)setCanvas:(launcher::MacCanvas*)canvas {
    painter = canvas;
}

- (void)drawRect:(NSRect)rect {
    const auto size = self.bounds.size;
    CGContextScaleCTM(NSGraphicsContext.currentContext.CGContext, size.width / launcher::width,
                      size.height / launcher::height);
    const auto angle = static_cast<float>(std::fmod(NSProcessInfo.processInfo.systemUptime, 1.2) * 300);
    launcher::draw(*painter, panel.state, panel.hover, angle);
}

- (void)point:(NSPoint)location {
    NSPoint pos = [self convertPoint:location fromView:nil];
    panel.point(pos.x, pos.y, self.bounds.size.width, self.bounds.size.height);
}

- (void)mouseDown:(NSEvent*)event {
    [self point:event.locationInWindow];
    if (panel.hover && !panel.activate()) [self.window close];
}

- (void)keyDown:(NSEvent*)event {
    if (event.isARepeat) return;
    if (event.keyCode == 36 || event.keyCode == 76 || event.keyCode == 49) {
        if (!panel.activate()) [self.window close];
    } else if (event.modifierFlags & NSEventModifierFlagCommand) {
        NSString* key = event.charactersIgnoringModifiers;
        if ([key isEqualToString:@"q"] || [key isEqualToString:@"w"]) [self.window close];
    }
}

- (BOOL)updatePanel {
    if (!panel.poll()) return NO;
    [self point:self.window.mouseLocationOutsideOfEventStream];
    if (panel.dirty) {
        [(panel.hover ? NSCursor.pointingHandCursor : NSCursor.arrowCursor) set];
        self.needsDisplay = YES;
        panel.dirty = false;
    }
    return YES;
}
@end

namespace launcher {
namespace {
int window(MacCanvas& painter) {
    [NSApplication sharedApplication];
    [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    [NSApp finishLaunching];
    painter.setIcon();
    const auto area = NSScreen.mainScreen.visibleFrame.size;
    const auto scale = std::min({1.0, (area.width - 32) / width, (area.height - 70) / height});
    if (scale <= 0) return 1;
    const auto bounds = NSMakeRect(0, 0, width * scale, height * scale);
    auto* window = [[NSWindow alloc] initWithContentRect:bounds
                                               styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                                                         NSWindowStyleMaskMiniaturizable
                                                 backing:NSBackingStoreBuffered
                                                   defer:NO];
    window.releasedWhenClosed = NO;
    window.title = @"RoleplayCity";
    auto* panel = [[RPCPanel alloc] initWithFrame:bounds];
    [panel setCanvas:&painter];
    window.contentView = panel;
    [window makeFirstResponder:panel];
    [window center];
    [window makeKeyAndOrderFront:nil];
    if (@available(macOS 14.0, *))
        [NSApp activate];
    else
        [NSApp activateIgnoringOtherApps:YES];

    while (window.visible || window.miniaturized) {
        @autoreleasepool {
            if (![panel updatePanel]) break;
            [NSApp updateWindows];
            auto* event = [NSApp nextEventMatchingMask:NSEventMaskAny
                                             untilDate:[NSDate dateWithTimeIntervalSinceNow:1.0 / 30]
                                                inMode:NSDefaultRunLoopMode
                                               dequeue:YES];
            if (event) [NSApp sendEvent:event];
        }
    }
    [window close];
    return 0;
}
} // namespace

int run(const std::filesystem::path& preview, bool check) {
    @autoreleasepool {
        MacCanvas painter;
        if (!painter.loaded()) return 2;
        if (check) return 0;
        if (preview.empty()) return window(painter);
        return previewFrames(preview,
                             [&](const Status& state, const auto& file) { return painter.save(state, file); })
                   ? 0
                   : 1;
    }
}
} // namespace launcher
