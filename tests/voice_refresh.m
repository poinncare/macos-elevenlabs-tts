#define main TTSApplicationMain
#import "../main.m"
#undef main

@interface TestTTSApp : TTSApp
@property NSUInteger refreshCount;
@end
@implementation TestTTSApp
- (void)loadVoicesShowingErrors:(BOOL)showErrors { self.refreshCount++; }
@end

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        TestTTSApp *app = [TestTTSApp new];
        app.voices = @[@{@"voice_id": DefaultVoice, @"name": @"George"}];
        [app showVoiceWindow:nil];
        if (app.refreshCount != 1) { NSLog(@"Opening the window must refresh voices"); return 1; }
        for (NSView *view in app.voiceWindow.contentView.subviews) {
            if ([view isKindOfClass:NSStackView.class]) for (NSView *row in ((NSStackView *)view).arrangedSubviews)
                if ([row isKindOfClass:NSStackView.class]) for (NSView *control in ((NSStackView *)row).arrangedSubviews)
                    if ([control isKindOfClass:NSButton.class] && [((NSButton *)control).title isEqualToString:@"Обновить список"]) { NSLog(@"The manual refresh button must be removed"); return 1; }
        }
        NSMenu *menu = [NSMenu new];
        [app menuNeedsUpdate:menu];
        for (NSMenuItem *item in menu.itemArray) {
            if ([item.title containsString:@"Обновить список голосов"]) { NSLog(@"The manual refresh menu item must be removed"); return 1; }
        }
        [app.voiceWindow close];
        NSLog(@"Voice refresh checks passed");
    }
    return 0;
}
