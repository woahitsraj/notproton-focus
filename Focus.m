#import <AppKit/AppKit.h>
#include <crt_externs.h>

static BOOL gameProcess(void) {
    const char *root = getenv("STEAM_COMPAT_INSTALL_PATH");
    const char *prefix = getenv("WINEPREFIX");
    if (!root || root[0] != '/' || !prefix) return NO;
    NSString *folder = [@(root).stringByResolvingSymlinksInPath.lowercaseString stringByAppendingString:@"/"];
    for (char **arg = *_NSGetArgv(); *arg; ++arg) {
        NSString *path = [@(*arg) stringByReplacingOccurrencesOfString:@"\\" withString:@"/"];
        if (![path.pathExtension.lowercaseString isEqual:@"exe"]) continue;
        if (path.length > 3 && [path characterAtIndex:1] == ':') {
            path = [NSString stringWithFormat:@"%s/dosdevices/%@/%@", prefix,
                    [path substringToIndex:2].lowercaseString, [path substringFromIndex:3]];
        }
        if ([path.stringByResolvingSymlinksInPath.lowercaseString hasPrefix:folder]) return YES;
    }
    return NO;
}

static NSWindow *fullscreenWindow(void) {
    for (NSWindow *window in NSApp.windows) {
        if (!window.isVisible || window.isMiniaturized || !window.canBecomeKeyWindow ||
            window.parentWindow || window.attachedSheet || window.alphaValue == 0) continue;
        NSScreen *screen = window.screen;
        if (!screen) continue;
        NSRect area = NSIntersectionRect(window.frame, screen.frame);
        if (area.size.width >= 0.8 * screen.frame.size.width &&
            area.size.height >= 0.8 * screen.frame.size.height) return window;
    }
    return nil;
}

static BOOL recentInput(double seconds) {
    const CGEventType events[] = { kCGEventKeyDown, kCGEventLeftMouseDown, kCGEventRightMouseDown,
                                   kCGEventOtherMouseDown, kCGEventFlagsChanged };
    for (size_t i = 0; i < sizeof(events) / sizeof(events[0]); ++i) {
        if (CGEventSourceSecondsSinceLastEventType(kCGEventSourceStateHIDSystemState, events[i]) < seconds)
            return YES;
    }
    return NO;
}

static void requestHandoff(void) {
    NSString *path = [NSHomeDirectory() stringByAppendingPathComponent:
        @"Library/Application Support/notproton/focus/NotProton Focus.app"];
    // Keep Wine's Intel-only overlays out of the native helper.
    NSTask *task = [NSTask new];
    task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/open"];
    task.arguments = @[@"-n", path, @"--args", @(getpid()).stringValue];
    task.environment = @{@"HOME": NSHomeDirectory(), @"PATH": @"/usr/bin:/bin"};
    NSError *error = nil;
    if (![task launchAndReturnError:&error])
        fprintf(stderr, "[NotProtonFocus] Handoff failed: %s\n", error.localizedDescription.UTF8String);
}

static void checkFocus(void) {
    static double deadline, ready, focused, lastSteam;
    static unsigned attempts;
    double now = NSProcessInfo.processInfo.systemUptime;
    if (!deadline) deadline = now + 60;
    if (now >= deadline || NSApp.isHidden || NSApp.modalWindow) {
        fprintf(stderr, "[NotProtonFocus] Stopped watching after %u requests\n", attempts);
        return;
    }

    NSRunningApplication *front = NSWorkspace.sharedWorkspace.frontmostApplication;
    BOOL steam = [front.bundleIdentifier isEqual:@"com.valvesoftware.steam"] ||
                 [front.bundleIdentifier isEqual:@"com.valvesoftware.steam.helper"];
    BOOL game = front.processIdentifier == getpid();
    BOOL helper = [front.bundleIdentifier isEqual:@"com.woahitsraj.notproton.focus"];
    if (steam) lastSteam = now;
    // Big Picture can hide itself and briefly reactivate the previous desktop app.
    BOOL handoff = lastSteam && !focused && now - lastSteam < 6 && !recentInput(now - lastSteam + 0.5);
    if (front && !steam && !game && !helper && !handoff) {
        fprintf(stderr, "[NotProtonFocus] Another app is active, leaving focus alone\n");
        return;
    }

    NSWindow *window = fullscreenWindow();
    if (window) {
        if (!ready) {
            ready = now;
            deadline = MIN(deadline, now + 5);
            fprintf(stderr, "[NotProtonFocus] Game window ready, front=%s\n", front.bundleIdentifier.UTF8String ?: "unknown");
        }
        if (game && window.isKeyWindow) {
            if (!focused) focused = now;
            if (now - focused >= 1.5) {
                fprintf(stderr, "[NotProtonFocus] Game has keyboard focus\n");
                return;
            }
        } else if ((steam || game || handoff) && attempts < 2 && now - ready >= 0.25 + attempts) {
            focused = 0;
            fprintf(stderr, "[NotProtonFocus] Requesting game focus (%u)\n", ++attempts);
            [window makeKeyAndOrderFront:nil];
            if (attempts == 1) [NSApp activate];
            else requestHandoff();
        }
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 250 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        checkFocus();
    });
}

__attribute__((constructor)) static void startFocus(void) {
    @autoreleasepool {
        if (!gameProcess()) return;
        fprintf(stderr, "[NotProtonFocus] Waiting for fullscreen window\n");
        dispatch_async(dispatch_get_main_queue(), ^{ checkFocus(); });
    }
}
