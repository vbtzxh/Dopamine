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
    NSArray *lines = @[
        [@"Starting on iOS " stringByAppendingString:[DOEnvironmentManager sharedManager].systemVersion],
        @"Gathering system information",
        [@"Launching " stringByAppendingString:chosen(@"selectedKernelExploit", exploits.preferredKernelExploit)],
        [@"Running " stringByAppendingString:chosen(@"selectedPACBypass", exploits.preferredPACBypass)],
        [@"Running " stringByAppendingString:chosen(@"selectedPPLBypass", exploits.preferredPPLBypass)],
        @"Building trust cache", @"Extracting bootstrap", @"Installing package managers",
        @"Done (simulator by VsakTech)"];
    for (NSString *line in lines) {
        dispatch_sync(dispatch_get_main_queue(), ^{
            [[DOUIManager sharedInstance] sendLog:line debug:NO];
        });
        [NSThread sleepForTimeInterval:0.7];
    }
}

- (void)finalize
{
    [[DOEnvironmentManager sharedManager] setSimulatedJailbroken:YES];
}

@end
