#import "DOJailbreaker.h"
#import "DOEnvironmentManager.h"
#import "DOUIManager.h"
#import "DOExploitManager.h"
#import "DOPreferenceManager.h"

@implementation DOJailbreaker

- (void)runSimulation
{
    DOExploitManager *exploits = [DOExploitManager sharedManager];
    DOPreferenceManager *preferences = [DOPreferenceManager sharedManager];

    NSString *(^selectedName)(NSString *, DOExploit *) = ^NSString *(NSString *key, DOExploit *fallback) {
        id preference = [preferences preferenceValueForKey:key];
        if ([preference isKindOfClass:[NSString class]] && [(NSString *)preference length] > 0) {
            return (NSString *)preference;
        }
        return fallback.name ?: @"Unknown";
    };

    NSString *kernel = selectedName(@"selectedKernelExploit", exploits.preferredKernelExploit);
    NSString *pac = selectedName(@"selectedPACBypass", exploits.preferredPACBypass);
    NSString *ppl = selectedName(@"selectedPPLBypass", exploits.preferredPPLBypass);
    NSString *systemVersion = [DOEnvironmentManager sharedManager].systemVersion ?: @"Unknown";

    NSArray<NSString *> *lines = @[
        [NSString stringWithFormat:@"Starting jailbreak on iOS %@", systemVersion],
        @"Gathering system information",
        @"Validating device environment",
        @"Loading kernel offsets",
        @"Patchfinding kernel mapping",
        [NSString stringWithFormat:@"Launching %@ kernel exploit", kernel],
        @"Established kernel read/write capability",
        [NSString stringWithFormat:@"Running %@ PAC bypass", pac],
        @"Applying kernel protections",
        [NSString stringWithFormat:@"Running %@ PPL bypass", ppl],
        @"Elevating privileges",
        @"Building trust cache",
        @"Loading trust cache",
        @"Initializing jailbreak environment",
        @"Locating jailbreak root",
        @"Preparing jailbreak bootstrap",
        @"Extracting bootstrap",
        @"Finalizing bootstrap",
        @"Installing package managers",
        @"Setting up tweak loader",
        @"Applying boot logo",
        @"Refreshing app icons",
        @"Jailbreak completed successfully"
    ];

    for (NSString *line in lines) {
        dispatch_sync(dispatch_get_main_queue(), ^{
            [[DOUIManager sharedInstance] sendLog:line debug:NO];
        });

        uint32_t delayRange = 50;
        [NSThread sleepForTimeInterval:0.35 + (double)arc4random_uniform(delayRange) / 100.0];
    }
}

- (void)finalize
{
    [[DOEnvironmentManager sharedManager] setSimulatedJailbroken:YES];
}

@end
