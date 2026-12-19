#import <AppKit/AppKit.h>

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc != 2) return 1;
        NSRunningApplication *game = [NSRunningApplication runningApplicationWithProcessIdentifier:atoi(argv[1])];
        if (!game || game.terminated) return 1;
        [NSApplication sharedApplication];
        [NSNotificationCenter.defaultCenter addObserverForName:NSApplicationDidBecomeActiveNotification
            object:NSApp queue:nil usingBlock:^(NSNotification *note) {
                (void)note;
                [NSApp yieldActivationToApplication:game];
                [game activateFromApplication:NSRunningApplication.currentApplication options:0];
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 400 * NSEC_PER_MSEC),
                               dispatch_get_main_queue(), ^{ [NSApp terminate:nil]; });
            }];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC),
                       dispatch_get_main_queue(), ^{ [NSApp terminate:nil]; });
        [NSApp run];
    }
}
