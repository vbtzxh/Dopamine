#import "DOJailbreaker.h"
#import "DOEnvironmentManager.h"
#import "DOUIManager.h"

@implementation DOJailbreaker

- (void)runSimulation
{
    NSArray *lines = @[@"SIMULATION: nothing is modified",
        [@"Pretending to run on iOS " stringByAppendingString:[DOEnvironmentManager sharedManager].systemVersion],
        @"Gathering system information", @"Simulating kernel stage", @"Simulating PAC stage",
        @"Simulating PPL stage", @"Pretending to build trust cache", @"Pretending to extract bootstrap",
        @"Pretending to install package managers", @"Simulation complete (no respring)"];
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
