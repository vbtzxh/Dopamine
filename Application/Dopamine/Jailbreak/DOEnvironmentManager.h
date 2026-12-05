// Simulated environment. Nothing here touches the system.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DOEnvironmentManager : NSObject

+ (instancetype)sharedManager;

- (NSString *)appVersion;
- (NSString *)appVersionDisplayString;
- (NSString *)systemVersion;
- (NSArray<NSString *> *)simulatedVersions;
- (NSString *)versionSupportString;
- (NSString * _Nullable)jailbrokenVersion;

- (BOOL)isInstalledThroughTrollStore;
- (BOOL)isJailbroken;
- (BOOL)isJailbrokenWithOtherJailbreak;
- (BOOL)isBootstrapped;
- (BOOL)isSupported;
- (BOOL)isArm64e;
- (BOOL)isSPTM;
- (BOOL)isPACBypassRequired;

- (void)setSimulatedJailbroken:(BOOL)jailbroken;
- (void)resetSimulation;

- (void)respring;
- (void)showRespringThen:(void (^ _Nullable)(void))completion;
- (void)rebootUserspace;
- (void)reboot;
- (void)refreshJailbreakApps;
- (void)reinstallPackageManagers;
- (void)changeMobilePassword:(NSString *)password;
- (void)deleteBootstrap;
- (void)updateBootLogo;

- (BOOL)isTweakInjectionEnabled;
- (void)setTweakInjectionEnabled:(BOOL)enabled;
- (BOOL)isIDownloadEnabled;
- (void)setIDownloadLoaded:(BOOL)loaded needsUnsandbox:(BOOL)needsUnsandbox;
- (BOOL)isJailbreakHidden;
- (void)setJailbreakHidden:(BOOL)hidden;

@end

NS_ASSUME_NONNULL_END
