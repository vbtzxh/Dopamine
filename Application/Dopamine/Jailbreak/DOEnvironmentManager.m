#import "DOEnvironmentManager.h"
#import "DOPreferenceManager.h"
#import "DOSceneDelegate.h"

// Black screen with a spinner, drawn inside the app only.
@interface DORespringViewController : UIViewController
@end

@implementation DORespringViewController
- (BOOL)prefersStatusBarHidden { return YES; }
- (BOOL)prefersHomeIndicatorAutoHidden { return YES; }
- (void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.blackColor;
    UIActivityIndicatorView *spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    spinner.color = UIColor.whiteColor;
    spinner.hidesWhenStopped = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        [spinner startAnimating];
    });
    UILabel *label = [UILabel new];
    label.text = @"Simulator";
    label.font = [UIFont systemFontOfSize:11];
    label.textColor = [UIColor colorWithWhite:1 alpha:0.35];
    for (UIView *view in @[spinner, label]) {
        view.translatesAutoresizingMaskIntoConstraints = NO;
        [self.view addSubview:view];
        [view.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor].active = YES;
    }
    [spinner.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor].active = YES;
    [label.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-8].active = YES;
}
@end

@implementation DOEnvironmentManager {
    UIWindow *_respringWindow;
}

- (void)showRespringThen:(void (^)(void))completion
{
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_respringWindow) return;
        UIWindowScene *scene = (UIWindowScene *)UIApplication.sharedApplication.connectedScenes.anyObject;
        DOSceneDelegate *sceneDelegate = (DOSceneDelegate *)scene.delegate;
        UIWindow *appWindow = sceneDelegate.window;
        UIWindow *window = [[UIWindow alloc] initWithWindowScene:scene];
        window.windowLevel = UIWindowLevelAlert + 1;
        window.rootViewController = [DORespringViewController new];
        window.alpha = 0;
        [window makeKeyAndVisible];
        // Spring the interface away into the black screen
        [UIView animateWithDuration:0.55 delay:0 usingSpringWithDamping:0.85 initialSpringVelocity:0.4 options:0 animations:^{
            appWindow.transform = CGAffineTransformMakeScale(0.82, 0.82);
            window.alpha = 1;
        } completion:nil];
        self->_respringWindow = window;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            if (completion) completion();
            // Wait for the interface to reload behind the black screen
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                UIWindow *newWindow = sceneDelegate.window;
                appWindow.transform = CGAffineTransformIdentity;
                newWindow.transform = CGAffineTransformMakeScale(1.25, 1.25);
                [UIView animateWithDuration:0.4 animations:^{
                    self->_respringWindow.alpha = 0;
                }];
                // Bounce the reloaded interface back into place
                [UIView animateWithDuration:0.9 delay:0 usingSpringWithDamping:0.55 initialSpringVelocity:0.6 options:0 animations:^{
                    newWindow.transform = CGAffineTransformIdentity;
                } completion:^(BOOL finished) {
                    self->_respringWindow.hidden = YES;
                    self->_respringWindow = nil;
                }];
            });
        });
    });
}

+ (instancetype)sharedManager
{
    static DOEnvironmentManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ manager = [DOEnvironmentManager new]; });
    return manager;
}

- (DOPreferenceManager *)prefs { return [DOPreferenceManager sharedManager]; }

- (NSString *)appVersion { return [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"]; }
- (NSString *)appVersionDisplayString { return [self.appVersion stringByAppendingString:@" by VsakTech"]; }

- (NSArray<NSString *> *)simulatedVersions
{
    NSMutableArray *versions = [@[@"15.0", @"15.1", @"15.2", @"15.3", @"15.4", @"15.5", @"15.6", @"15.7", @"15.8",
        @"16.0", @"16.1", @"16.2", @"16.3", @"16.4", @"16.5", @"16.6", @"16.7",
        @"17.0", @"17.1", @"17.2", @"17.3", @"17.4", @"17.5", @"17.6", @"17.7",
        @"18.0", @"18.1", @"18.2", @"18.3", @"18.4", @"18.5", @"18.6", @"18.7",
        @"26.0", @"26.1"] mutableCopy];
    NSString *real = UIDevice.currentDevice.systemVersion;
    if (![versions containsObject:real]) [versions addObject:real];
    return versions;
}

- (NSString *)systemVersion
{
    NSString *saved = [self.prefs preferenceValueForKey:@"simulatedVersion"];
    return saved ?: UIDevice.currentDevice.systemVersion;
}

- (NSString *)versionSupportString { return @"iOS 15 - 27.2 beta 1"; }
- (NSString *)jailbrokenVersion { return self.isJailbroken ? self.appVersion : nil; }

- (BOOL)isInstalledThroughTrollStore { return NO; }
- (BOOL)isJailbroken { return [self.prefs boolPreferenceValueForKey:@"simulatedJailbroken" fallback:NO]; }
- (BOOL)isJailbrokenWithOtherJailbreak { return NO; }
- (BOOL)isBootstrapped { return self.isJailbroken; }
- (BOOL)isSupported { return YES; }
- (BOOL)isArm64e { return YES; }
- (BOOL)isSPTM { return NO; }
- (BOOL)isPACBypassRequired { return YES; }

- (void)setSimulatedJailbroken:(BOOL)jailbroken { [self.prefs setPreferenceValue:@(jailbroken) forKey:@"simulatedJailbroken"]; }
- (void)resetSimulation { [self setSimulatedJailbroken:NO]; }

// Every system action below only shows a message.
- (void)notify:(NSString *)action
{
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindowScene *scene = (UIWindowScene *)UIApplication.sharedApplication.connectedScenes.anyObject;
        UIViewController *top = scene.windows.firstObject.rootViewController;
        for (UIWindow *window in scene.windows) if (window.isKeyWindow) top = window.rootViewController;
        while (top.presentedViewController) top = top.presentedViewController;
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Simulator" message:[NSString stringWithFormat:@"%@: demo only, your device was not changed.", action] preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
        [top presentViewController:alert animated:YES completion:nil];
    });
}

- (void)respring { [self showRespringThen:^{ [DOSceneDelegate relaunch]; }]; }
- (void)rebootUserspace { [self respring]; }
- (void)reboot { [self notify:@"Reboot"]; }
- (void)refreshJailbreakApps { [self notify:@"Refreshing apps"]; }
- (void)reinstallPackageManagers { [self notify:@"Reinstalling package managers"]; }
- (void)changeMobilePassword:(NSString *)password { [self notify:@"Changing the password"]; }
- (void)deleteBootstrap { [self resetSimulation]; [self notify:@"Removing the jailbreak"]; }
- (void)updateBootLogo {}

- (BOOL)isTweakInjectionEnabled { return [self.prefs boolPreferenceValueForKey:@"tweakInjectionEnabled" fallback:YES]; }
- (void)setTweakInjectionEnabled:(BOOL)enabled {}
- (BOOL)isIDownloadEnabled { return [self.prefs boolPreferenceValueForKey:@"idownloadEnabled" fallback:NO]; }
- (void)setIDownloadLoaded:(BOOL)loaded needsUnsandbox:(BOOL)needsUnsandbox {}
- (BOOL)isJailbreakHidden { return [self.prefs boolPreferenceValueForKey:@"simulatedHidden" fallback:NO]; }
- (void)setJailbreakHidden:(BOOL)hidden { [self.prefs setPreferenceValue:@(hidden) forKey:@"simulatedHidden"]; }

@end
