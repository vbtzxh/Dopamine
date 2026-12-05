//
//  Jailbreaker.m
//  Dopamine — Simulator Edition
//
//  Purely simulated jailbreak flow. No exploit is loaded or executed.
//
#import "DOJailbreaker.h"
#import "DOUIManager.h"
#import "DOEnvironmentManager.h"
#import "DOPreferenceManager.h"

#include <unistd.h>

@implementation DOJailbreaker

- (BOOL)contiguousMappingWorkaroundNeeded
{
    return NO;
}

- (void)applyContiguousMappingWorkaround
{
    // Simulator mode never needs a memory workaround.
}

- (void)runWithError:(NSError **)errOut didRemoveJailbreak:(BOOL *)didRemove showLogs:(BOOL *)showLogs
{
    if (errOut) *errOut = nil;
    if (didRemove) *didRemove = NO;
    if (showLogs) *showLogs = YES;

    DOPreferenceManager *prefs = [DOPreferenceManager sharedManager];
    BOOL removeJailbreakEnabled = [prefs boolPreferenceValueForKey:@"removeJailbreakEnabled" fallback:NO];
    BOOL tweaksEnabled = [prefs boolPreferenceValueForKey:@"tweakInjectionEnabled" fallback:YES];
    BOOL idownloadEnabled = [prefs boolPreferenceValueForKey:@"idownloadEnabled" fallback:NO];
    BOOL appJITEnabled = [prefs boolPreferenceValueForKey:@"appJITEnabled" fallback:YES];
    NSString *osVersion = [NSProcessInfo processInfo].operatingSystemVersionString;
    NSString *detectedVersion = [DOEnvironmentManager sharedManager].systemVersion ?: osVersion;

    NSArray<NSString *> *lines = @[
        @"[Simulator] Dopamine Simulator Edition",
        @"[Simulator] Starting simulated jailbreak — no exploits are loaded",
        [NSString stringWithFormat:@"[Simulator] Device iOS %@ (%@)", detectedVersion, osVersion],
        [NSString stringWithFormat:@"[Simulator] Options: remove=%d tweaks=%d idownload=%d appJIT=%d", removeJailbreakEnabled, tweaksEnabled, idownloadEnabled, appJITEnabled],
        @"[Simulator] Gathering system information...",
        @"[Simulator] Preparing simulated environment...",
        @"[Simulator] Building simulated read/write primitive...",
        @"[Simulator] Cleaning up (nothing to clean)...",
        @"[Simulator] Elevating privileges (simulated)...",
        @"[Simulator] Installing simulated bootstrap...",
        @"[Simulator] Loading BaseBin trust cache (simulated)...",
        @"[Simulator] Initializing environment...",
        @"[Simulator] Applying protection (simulated)...",
        @"[Simulator] Checking for duplicate apps (simulated)...",
        @"[Simulator] Finalizing..."
    ];

    for (NSString *line in lines) {
        [[DOUIManager sharedInstance] sendLog:line debug:NO];
        usleep(220000);
    }

    if (removeJailbreakEnabled) {
        [prefs setPreferenceValue:@NO forKey:@"simulatorJailbroken"];
        [[DOEnvironmentManager sharedManager] setJailbroken:NO withVersion:@"Simulator"];
        [[DOUIManager sharedInstance] sendLog:@"[Simulator] Simulated jailbreak removed" debug:NO];
    } else {
        [prefs setPreferenceValue:@YES forKey:@"simulatorJailbroken"];
        [[DOEnvironmentManager sharedManager] setJailbroken:YES withVersion:@"Simulator"];
        [[DOUIManager sharedInstance] sendLog:@"[Simulator] Simulation complete — device is virtually jailbroken" debug:NO];
    }
}

- (void)finalize
{
    [[DOUIManager sharedInstance] sendLog:@"[Simulator] Simulated userspace reboot complete" debug:NO];
}

@end
