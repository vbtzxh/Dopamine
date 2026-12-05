#import "DOEnvironmentManager.h"
#import "DOPreferenceManager.h"
#import "DOSceneDelegate.h"

@interface DORespringViewController : UIViewController
@end

@implementation DORespringViewController

- (BOOL)prefersStatusBarHidden
{
    return YES;
}

- (BOOL)prefersHomeIndicatorAutoHidden
{
    return YES;
}

- (void)viewDidLoad
{
    [super viewDidLoad];

    self.view.backgroundColor = UIColor.blackColor;

    UIActivityIndicatorView *spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    spinner.translatesAutoresizingMaskIntoConstraints = NO;
    spinner.color = UIColor.whiteColor;
    spinner.hidesWhenStopped = YES;
    [self.view addSubview:spinner];

    UILabel *label = [[UILabel alloc] initWithFrame:CGRectZero];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = @"Restarting user interface…";
    label.textColor = UIColor.whiteColor;
    label.font = [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
    label.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:label];

    [NSLayoutConstraint activateConstraints:@[
        [spinner.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [spinner.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [label.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [label.topAnchor constraintEqualToAnchor:spinner.bottomAnchor constant:16.0],
        [label.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.view.leadingAnchor constant:24.0],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:self.view.trailingAnchor constant:-24.0]
    ]];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        [spinner startAnimating];
    });
}

@end

@interface DOEnvironmentManager ()
@property (nonatomic, strong, readonly) DOPreferenceManager *prefs;
- (void)notify:(NSString *)action;
@end

@implementation DOEnvironmentManager {
    UIWindow *_respringWindow;
}

- (void)showRespringThen:(void (^)(void))completion
{
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_respringWindow != nil) {
            return;
        }

        UIWindowScene *scene = nil;
        for (UIScene *connectedScene in UIApplication.sharedApplication.connectedScenes) {
            if ([connectedScene isKindOfClass:[UIWindowScene class]] && connectedScene.activationState != UISceneActivationStateUnattached) {
                scene = (UIWindowScene *)connectedScene;
                break;
            }
        }

        if (scene == nil || ![scene.delegate isKindOfClass:[DOSceneDelegate class]]) {
            if (completion != nil) {
                completion();
            }
            return;
        }

        DOSceneDelegate *sceneDelegate = (DOSceneDelegate *)scene.delegate;
        UIWindow *appWindow = sceneDelegate.window;
        if (appWindow == nil) {
            if (completion != nil) {
                completion();
            }
            return;
        }

        UIWindow *overlayWindow = [[UIWindow alloc] initWithWindowScene:scene];
        overlayWindow.windowLevel = UIWindowLevelAlert + 1;
        overlayWindow.rootViewController = [DORespringViewController new];
        overlayWindow.alpha = 0.0;
        self->_respringWindow = overlayWindow;
        [overlayWindow makeKeyAndVisible];

        [UIView animateWithDuration:0.55
                              delay:0.0
             usingSpringWithDamping:0.85
              initialSpringVelocity:0.4
                            options:UIViewAnimationOptionBeginFromCurrentState
                         animations:^{
            appWindow.transform = CGAffineTransformMakeScale(0.82, 0.82);
            overlayWindow.alpha = 1.0;
        } completion:nil];

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            if (completion != nil) {
                completion();
            }

            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                UIWindow *newWindow = sceneDelegate.window;
                if (newWindow == nil) {
                    overlayWindow.hidden = YES;
                    self->_respringWindow = nil;
                    return;
                }

                appWindow.transform = CGAffineTransformIdentity;
                newWindow.transform = CGAffineTransformMakeScale(1.25, 1.25);
                [UIView animateWithDuration:0.9
                                      delay:0.0
                     usingSpringWithDamping:0.55
                      initialSpringVelocity:0.6
                                    options:UIViewAnimationOptionBeginFromCurrentState
                                 animations:^{
                    newWindow.transform = CGAffineTransformIdentity;
                    overlayWindow.alpha = 0.0;
                } completion:^(BOOL finished) {
                    overlayWindow.hidden = YES;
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
    dispatch_once(&onceToken, ^{
        manager = [DOEnvironmentManager new];
    });
    return manager;
}

- (DOPreferenceManager *)prefs
{
    return [DOPreferenceManager sharedManager];
}

- (NSString *)appVersion
{
    return [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"Unknown";
}

- (NSString *)appVersionDisplayString
{
    return [self.appVersion stringByAppendingString:@" by VsakTech"];
}

- (NSArray<NSString *> *)simulatedVersions
{
    NSMutableArray<NSString *> *versions = [@[
        @"15.0", @"15.1", @"15.2", @"15.3", @"15.4", @"15.5", @"15.6", @"15.7", @"15.8",
        @"16.0", @"16.1", @"16.2", @"16.3", @"16.4", @"16.5", @"16.6", @"16.7",
        @"17.0", @"17.1", @"17.2", @"17.3", @"17.4", @"17.5", @"17.6", @"17.7",
        @"18.0", @"18.1", @"18.2", @"18.3", @"18.4", @"18.5", @"18.6", @"18.7",
        @"26.0", @"26.1"
    ] mutableCopy];

    NSString *actualVersion = UIDevice.currentDevice.systemVersion;
    if (actualVersion.length > 0 && ![versions containsObject:actualVersion]) {
        [versions addObject:actualVersion];
    }
    return versions;
}

- (NSString *)systemVersion
{
    id savedVersion = [self.prefs preferenceValueForKey:@"simulatedVersion"];
    if ([savedVersion isKindOfClass:[NSString class]] && [(NSString *)savedVersion length] > 0) {
        return savedVersion;
    }
    return UIDevice.currentDevice.systemVersion ?: @"Unknown";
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

- (void)setSimulatedJailbroken:(BOOL)jailbroken
{
    [self.prefs setPreferenceValue:@(jailbroken) forKey:@"simulatedJailbroken"];
}

- (void)resetSimulation
{
    [self setSimulatedJailbroken:NO];
}

// System actions are intentionally simulated; they do not modify the device.
- (void)notify:(NSString *)action
{
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindowScene *scene = nil;
        for (UIScene *connectedScene in UIApplication.sharedApplication.connectedScenes) {
            if ([connectedScene isKindOfClass:[UIWindowScene class]] && connectedScene.activationState == UISceneActivationStateForegroundActive) {
                scene = (UIWindowScene *)connectedScene;
                break;
            }
        }

        UIViewController *topViewController = nil;
        for (UIWindow *window in scene.windows) {
            if (window.isKeyWindow) {
                topViewController = window.rootViewController;
                break;
            }
        }
        while (topViewController.presentedViewController != nil) {
            topViewController = topViewController.presentedViewController;
        }
        if (topViewController == nil) {
            return;
        }

        NSString *message = [NSString stringWithFormat:@"%@: demo only; your device was not changed.", action];
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Simulator"
                                                                       message:message
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
        [topViewController presentViewController:alert animated:YES completion:nil];
    });
}

- (void)respring
{
    [self showRespringThen:^{
        [DOSceneDelegate relaunch];
    }];
}

- (void)rebootUserspace { [self respring]; }
- (void)reboot { [self notify:@"Reboot"]; }
- (void)refreshJailbreakApps { [self notify:@"Refreshing apps"]; }
- (void)reinstallPackageManagers { [self notify:@"Reinstalling package managers"]; }

- (void)changeMobilePassword:(NSString *)password
{
    (void)password;
    [self notify:@"Changing the password"];
}

- (void)deleteBootstrap
{
    [self resetSimulation];
    [self notify:@"Removing the jailbreak"];
}

- (void)updateBootLogo {}

- (BOOL)isTweakInjectionEnabled
{
    return [self.prefs boolPreferenceValueForKey:@"tweakInjectionEnabled" fallback:YES];
}

- (void)setTweakInjectionEnabled:(BOOL)enabled
{
    [self.prefs setPreferenceValue:@(enabled) forKey:@"tweakInjectionEnabled"];
}

- (BOOL)isIDownloadEnabled
{
    return [self.prefs boolPreferenceValueForKey:@"idownloadEnabled" fallback:NO];
}

- (void)setIDownloadLoaded:(BOOL)loaded needsUnsandbox:(BOOL)needsUnsandbox
{
    [self.prefs setPreferenceValue:@(loaded) forKey:@"idownloadLoaded"];
    [self.prefs setPreferenceValue:@(needsUnsandbox) forKey:@"idownloadNeedsUnsandbox"];
}

- (BOOL)isJailbreakHidden
{
    return [self.prefs boolPreferenceValueForKey:@"simulatedHidden" fallback:NO];
}

- (void)setJailbreakHidden:(BOOL)hidden
{
    [self.prefs setPreferenceValue:@(hidden) forKey:@"simulatedHidden"];
}

@end
