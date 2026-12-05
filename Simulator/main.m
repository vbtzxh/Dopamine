// Dopamine Simulator: a visual imitation only.
// It uses public UIKit APIs, runs no exploit, never resprings and changes nothing on the device.
#import <UIKit/UIKit.h>

static NSString *const kVersionKey = @"simulatedVersion";

static NSArray<NSString *> *SimVersions(void) {
    return @[@"15.0", @"15.8", @"16.0", @"16.7", @"17.0", @"17.7", @"18.0", @"18.7", @"26.0", @"26.1"];
}

@interface SimViewController : UIViewController
@property (nonatomic) UILabel *subtitle;
@property (nonatomic) UIButton *versionButton;
@property (nonatomic) UIButton *jailbreakButton;
@property (nonatomic) UIButton *resetButton;
@property (nonatomic) UITextView *logView;
@property (nonatomic) NSTimer *timer;
@property (nonatomic) NSUInteger step;
@end

@implementation SimViewController

- (UIStatusBarStyle)preferredStatusBarStyle { return UIStatusBarStyleLightContent; }

- (UILabel *)labelWithText:(NSString *)text size:(CGFloat)size {
    UILabel *label = [UILabel new];
    label.text = text;
    label.textColor = UIColor.whiteColor;
    label.font = [UIFont systemFontOfSize:size weight:UIFontWeightMedium];
    label.numberOfLines = 0;
    return label;
}

- (UIButton *)buttonWithTitle:(NSString *)title action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [button setTitleColor:[UIColor colorWithWhite:1 alpha:0.5] forState:UIControlStateDisabled];
    button.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    button.backgroundColor = [UIColor colorWithWhite:0 alpha:0.35];
    button.layer.cornerRadius = 12;
    [button.heightAnchor constraintEqualToConstant:52].active = YES;
    if (action) [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.blackColor;

    UIImageView *background = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"background.jpg"]];
    background.contentMode = UIViewContentModeScaleAspectFill;
    background.frame = self.view.bounds;
    background.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:background];

    UIImageView *logo = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"Dopamine"]];
    logo.contentMode = UIViewContentModeScaleAspectFit;
    [logo.heightAnchor constraintEqualToConstant:40].active = YES;

    UILabel *banner = [self labelWithText:@"SIMULATOR — your device is not jailbroken or modified" size:13];
    banner.textColor = UIColor.systemYellowColor;
    banner.textAlignment = NSTextAlignmentCenter;
    self.subtitle = [self labelWithText:@"" size:15];
    self.subtitle.textAlignment = NSTextAlignmentCenter;

    self.versionButton = [self buttonWithTitle:@"" action:nil];
    self.versionButton.showsMenuAsPrimaryAction = YES;

    self.logView = [UITextView new];
    self.logView.editable = NO;
    self.logView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.35];
    self.logView.textColor = UIColor.whiteColor;
    self.logView.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.logView.layer.cornerRadius = 12;

    self.jailbreakButton = [self buttonWithTitle:@"" action:@selector(start)];
    self.resetButton = [self buttonWithTitle:@"Reset simulation" action:@selector(reset)];

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[logo, self.subtitle, banner, self.versionButton, self.logView, self.jailbreakButton, self.resetButton]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 14;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    NSLayoutConstraint *width = [stack.widthAnchor constraintEqualToAnchor:safe.widthAnchor constant:-48];
    width.priority = UILayoutPriorityDefaultHigh;
    [NSLayoutConstraint activateConstraints:@[
        width,
        [stack.widthAnchor constraintLessThanOrEqualToConstant:500],
        [stack.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
        [stack.topAnchor constraintEqualToAnchor:safe.topAnchor constant:20],
        [stack.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-20],
    ]];

    [self reset];
}

- (NSString *)version {
    NSString *saved = [NSUserDefaults.standardUserDefaults stringForKey:kVersionKey];
    return [SimVersions() containsObject:saved] ? saved : SimVersions().firstObject;
}

- (void)refreshVersion {
    NSString *current = [self version];
    self.subtitle.text = [NSString stringWithFormat:@"Simulating iOS %@\nReal system: iOS %@", current, UIDevice.currentDevice.systemVersion];
    [self.versionButton setTitle:[NSString stringWithFormat:@"Simulated version: iOS %@", current] forState:UIControlStateNormal];
    NSMutableArray<UIAction *> *actions = [NSMutableArray new];
    __weak typeof(self) weakSelf = self;
    for (NSString *version in SimVersions()) {
        UIAction *action = [UIAction actionWithTitle:[@"iOS " stringByAppendingString:version] image:nil identifier:nil handler:^(UIAction *a) {
            [NSUserDefaults.standardUserDefaults setObject:version forKey:kVersionKey];
            [weakSelf reset];
        }];
        action.state = [version isEqualToString:current] ? UIMenuElementStateOn : UIMenuElementStateOff;
        [actions addObject:action];
    }
    self.versionButton.menu = [UIMenu menuWithTitle:@"" children:actions];
}

- (void)reset {
    [self.timer invalidate];
    self.timer = nil;
    self.step = 0;
    self.logView.text = @"Ready. Everything shown here is pretend.\n";
    [self.jailbreakButton setTitle:@"Jailbreak (simulated)" forState:UIControlStateNormal];
    self.jailbreakButton.enabled = YES;
    self.versionButton.enabled = YES;
    [self refreshVersion];
}

- (void)start {
    self.jailbreakButton.enabled = NO;
    self.versionButton.enabled = NO;
    [self.jailbreakButton setTitle:@"Simulating…" forState:UIControlStateNormal];
    __weak typeof(self) weakSelf = self;
    self.timer = [NSTimer scheduledTimerWithTimeInterval:0.8 repeats:YES block:^(NSTimer *t) {
        [weakSelf tick];
    }];
}

- (void)tick {
    NSArray<NSString *> *lines = @[
        [NSString stringWithFormat:@"Preparing pretend environment for iOS %@", [self version]],
        @"Pretending to find the kernel",
        @"Pretending to set up the bootstrap",
        @"Pretending to install a package manager",
        @"Finishing (no respring, no reboot)",
        @"Simulation complete. Nothing was changed.",
    ];
    self.logView.text = [self.logView.text stringByAppendingFormat:@"> %@\n", lines[self.step]];
    [self.logView scrollRangeToVisible:NSMakeRange(self.logView.text.length - 1, 1)];
    if (++self.step == lines.count) {
        [self.timer invalidate];
        self.timer = nil;
        [self.jailbreakButton setTitle:@"Jailbroken (simulated)" forState:UIControlStateNormal];
        self.versionButton.enabled = YES;
    }
}

@end

@interface SimAppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic) UIWindow *window;
@end

@implementation SimAppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [SimViewController new];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(SimAppDelegate.class));
    }
}
