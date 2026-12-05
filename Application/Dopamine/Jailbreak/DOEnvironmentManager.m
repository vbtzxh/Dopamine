#import "DOEnvironmentManager.h"
#import "DOPreferenceManager.h"

@implementation DOEnvironmentManager

+ (instancetype)sharedManager
{
    static DOEnvironmentManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ manager = [DOEnvironmentManager new]; });
    return manager;
}

- (DOPreferenceManager *)prefs { return [DOPreferenceManager sharedManager]; }

- (NSString *)appVersion { return [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"]; }
- (NSString *)appVersionDisplayString { return [self.appVersion stringByAppendingString:@" Simulator"]; }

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

- (NSString *)versionSupportString { return [NSString stringWithFormat:@"Simulating iOS %@", self.systemVersion]; }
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
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Simulator" message:[NSString stringWithFormat:@"%@ is simulated. Nothing happened to your device.", action] preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
        [top presentViewController:alert animated:YES completion:nil];
    });
}

- (void)respring { [self notify:@"Respring"]; }
- (void)rebootUserspace { [self notify:@"Userspace reboot"]; }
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
