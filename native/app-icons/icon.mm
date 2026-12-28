#include "icon.hpp"

#import <AppKit/AppKit.h>

// The game has its own Dock entry even when started by the updater.
void rpc::setApplicationIcon() {
    @autoreleasepool {
        NSString* root = NSFileManager.defaultManager.currentDirectoryPath;
        NSString* file = [root stringByAppendingPathComponent:@"assets/roleplaycity.png"];
        NSImage* icon = [[NSImage alloc] initWithContentsOfFile:file];
        if (icon) NSApp.applicationIconImage = icon;
        [icon release];
    }
}
