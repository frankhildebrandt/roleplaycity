#include "icon.hpp"

#import <AppKit/AppKit.h>

// The game and UI have their own Dock entries even when launched by the bundled updater.
void rpc::setApplicationIcon() {
    @autoreleasepool {
        NSString* root = NSFileManager.defaultManager.currentDirectoryPath;
        NSString* file = [root stringByAppendingPathComponent:@"assets/roleplaycity.png"];
        NSImage* icon = [[NSImage alloc] initWithContentsOfFile:file];
        if (icon) NSApp.applicationIconImage = icon;
        [icon release];
    }
}
