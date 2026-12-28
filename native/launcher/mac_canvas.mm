#include "mac_canvas.hpp"

namespace launcher {
namespace {
NSRect rect(Box b) {
    return NSMakeRect(b.x, b.y, b.w, b.h);
}

NSColor* ink(Color rgb, float alpha = 1) {
    return [NSColor colorWithSRGBRed:(rgb >> 16) / 255.0
                               green:((rgb >> 8) & 255) / 255.0
                                blue:(rgb & 255) / 255.0
                               alpha:alpha];
}

NSImage* artwork(const char* file) {
    auto* image = [[NSImage alloc] initWithContentsOfFile:@(file)];
    return image.valid ? image : nil;
}
} // namespace

MacCanvas::MacCanvas() : photo(artwork(backdrop)), badge(artwork(logo)) {}

bool MacCanvas::loaded() const {
    return photo && badge;
}

void MacCanvas::setIcon() const {
    NSApp.applicationIconImage = badge;
}

void MacCanvas::picture(bool icon, Box box) {
    [(icon ? badge : photo) drawInRect:rect(box)
                              fromRect:NSZeroRect
                             operation:NSCompositingOperationSourceOver
                              fraction:1
                        respectFlipped:YES
                                 hints:nil];
}

void MacCanvas::fade(Box box, bool horizontal, float from, float to) {
    NSGradient* gradient = [[NSGradient alloc] initWithStartingColor:ink(0x081823, from)
                                                         endingColor:ink(0x081823, to)];
    [gradient drawInRect:rect(box) angle:horizontal ? 0 : 90];
}

void MacCanvas::fill(Box box, Color color, float radius) {
    [ink(color) setFill];
    [[NSBezierPath bezierPathWithRoundedRect:rect(box) xRadius:radius yRadius:radius] fill];
}

void MacCanvas::text(std::string_view value, Box box, Font face, float size, Color color, bool center) {
    NSString* name = face == Font::body ? @"Arial" : face == Font::bold ? @"Arial-BoldMT" : @"Georgia-Bold";
    NSFont* font = [NSFont fontWithName:name size:size];
    if (!font) font = [NSFont systemFontOfSize:size];
    auto* style = [[NSMutableParagraphStyle alloc] init];
    if (center) style.alignment = NSTextAlignmentCenter;
    auto* text = [[NSString alloc] initWithBytes:value.data()
                                          length:value.size()
                                        encoding:NSUTF8StringEncoding];
    [text drawWithRect:rect(box)
               options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingTruncatesLastVisibleLine
            attributes:@{
                NSFontAttributeName : font,
                NSForegroundColorAttributeName : ink(color),
                NSParagraphStyleAttributeName : style
            }];
}

void MacCanvas::ring(float x, float y, float radius, float angle, float sweep, Color color) {
    auto* path = [NSBezierPath bezierPath];
    [path appendBezierPathWithArcWithCenter:NSMakePoint(x, y)
                                     radius:radius
                                 startAngle:angle
                                   endAngle:angle + sweep];
    path.lineWidth = 2;
    [ink(color) setStroke];
    [path stroke];
}

void MacCanvas::triangle(float x, float y, bool down, Color color) {
    auto* path = [NSBezierPath bezierPath];
    [path moveToPoint:down ? NSMakePoint(x - 6, y) : NSMakePoint(x - 13, y - 8)];
    [path lineToPoint:down ? NSMakePoint(x + 6, y) : NSMakePoint(x - 13, y + 8)];
    [path lineToPoint:down ? NSMakePoint(x, y + 8) : NSMakePoint(x, y)];
    [ink(color) setFill];
    [path fill];
}

// Use the window's top-left coordinate system even when there is no display.
bool MacCanvas::save(const Status& state, const std::filesystem::path& file) {
    auto* image = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:nil
                                                          pixelsWide:width
                                                          pixelsHigh:height
                                                       bitsPerSample:8
                                                     samplesPerPixel:4
                                                            hasAlpha:YES
                                                            isPlanar:NO
                                                      colorSpaceName:NSDeviceRGBColorSpace
                                                         bytesPerRow:0
                                                        bitsPerPixel:0];
    auto* buffer = [NSGraphicsContext graphicsContextWithBitmapImageRep:image];
    if (!buffer) return false;
    [NSGraphicsContext saveGraphicsState];
    NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithCGContext:buffer.CGContext
                                                                               flipped:YES];
    CGContextTranslateCTM(buffer.CGContext, 0, height);
    CGContextScaleCTM(buffer.CGContext, 1, -1);
    draw(*this, state);
    [NSGraphicsContext restoreGraphicsState];
    NSData* png = [image representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    return [png writeToFile:@(file.c_str()) atomically:YES];
}
} // namespace launcher
