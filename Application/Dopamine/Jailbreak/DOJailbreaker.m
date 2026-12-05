#import "DOJailbreaker.h"
#import "DOEnvironmentManager.h"
#import "DOUIManager.h"
#import "DOExploitManager.h"
#import "DOPreferenceManager.h"

@implementation DOJailbreaker

- (void)runSimulation
{
    DOExploitManager *exploits = [DOExploitManager sharedManager];
    NSString *(^chosen)(NSString *, DOExploit *) = ^(NSString *key, DOExploit *fallback) {
        return (NSString *)([[DOPreferenceManager sharedManager] preferenceValueForKey:key] ?: fallback.name);
    };
    NSString *kernel = chosen(@"selectedKernelExploit", exploits.preferredKernelExploit);
    NSString *pac = chosen(@"selectedPACBypass", exploits.preferredPACBypass);
    NSString *ppl = chosen(@"selectedPPLBypass", exploits.preferredPPLBypass);
    NSArray *lines = @[
        [@"Starting on iOS " stringByAppendingString:[DOEnvironmentManager sharedManager].systemVersion],
        @"Gathering system information", @"Loading offsets", @"Patchfinding kernel",
        [@"Launching " stringByAppendingString:kernel @"......",
        @"Got kernel read/write",
        [@"Running " stringByAppendingString:pac], @"Loading Modules for second step",
        [@"Running " stringByAppendingString:ppl], @"ahhhhhh 67 jkjk",
        @"Elevating privileges", @"Building trust cache", @"Loading trust cache",
        @"Initializing environment", @"Locating jailbreak root", @"Extracting bootstrap",
        @"Finalizing bootstrap", @"Installing package managers", @"Setting up tweak loader",
        @"Applying boot logo", @"Refreshing app icons", @"Done"];
    for (NSString *line in lines) {
        dispatch_sync(dispatch_get_main_queue(), ^{
            [[DOUIManager sharedInstance] sendLog:line debug:NO];
        });
        [NSThread sleepForTimeInterval:0.35 + arc4random_uniform(50) / 100.0];
    }
}

- (void)finalize
{
    [[DOEnvironmentManager sharedManager] setSimulatedJailbroken:YES];
}

@end
