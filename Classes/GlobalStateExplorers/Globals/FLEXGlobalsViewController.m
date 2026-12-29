//
//  FLEXGlobalsViewController.m
//  Flipboard
//
//  Created by Ryan Olson on 2014-05-03.
//  Copyright (c) 2020 FLEX Team. All rights reserved.
//

#import "FLEXGlobalsViewController.h"
#import "FLEXUtility.h"
#import "FLEXRuntimeUtility.h"
#import "FLEXObjcRuntimeViewController.h"
#import "FLEXKeychainViewController.h"
#import "FLEXAPNSViewController.h"
#import "FLEXObjectExplorerViewController.h"
#import "FLEXObjectExplorerFactory.h"
#import "FLEXLiveObjectsController.h"
#import "FLEXFileBrowserController.h"
#import "FLEXCookiesViewController.h"
#import "FLEXGlobalsEntry.h"
#import "FLEXManager+Private.h"
#import "FLEXSystemLogViewController.h"
#import "FLEXNetworkMITMViewController.h"
#import "FLEXAddressExplorerCoordinator.h"
#import "FLEXGlobalsSection.h"
#import "UIBarButtonItem+FLEX.h"


#if __has_include(<UIKit/UIGlassEffect.h>)
#import <UIKit/UIGlassEffect.h>
#endif

// A light, self-contained notice presented by the existing debug menu.
@interface FLEXCNLocalizationNoticeController : UIViewController
@property (nonatomic) BOOL dismissTimerStarted;
- (void)dismissNotice;
@end

@implementation FLEXCNLocalizationNoticeController

- (void)viewDidLoad {
    [super viewDidLoad];

    if (@available(iOS 13.0, *)) {
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleLight;
    }
    self.view.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.22];
    self.view.accessibilityViewIsModal = YES;

    UIVisualEffect *effect = nil;
#if __has_include(<UIKit/UIGlassEffect.h>)
    if (@available(iOS 26.0, *)) {
        effect = [[UIGlassEffect alloc] init];
    }
#endif
    if (!effect) {
        if (@available(iOS 13.0, *)) {
            effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialLight];
        } else {
            effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleExtraLight];
        }
    }

    UIView *shadowHost = [UIView new];
    shadowHost.translatesAutoresizingMaskIntoConstraints = NO;
    shadowHost.layer.shadowColor = UIColor.blackColor.CGColor;
    shadowHost.layer.shadowOpacity = 0.22;
    shadowHost.layer.shadowRadius = 22.0;
    shadowHost.layer.shadowOffset = CGSizeMake(0.0, 10.0);
    [self.view addSubview:shadowHost];

    UIVisualEffectView *glass = [[UIVisualEffectView alloc] initWithEffect:effect];
    glass.translatesAutoresizingMaskIntoConstraints = NO;
    glass.layer.cornerRadius = 26.0;
    glass.layer.borderWidth = 1.0;
    glass.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.85].CGColor;
    glass.clipsToBounds = YES;
    glass.contentView.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.86];
    [shadowHost addSubview:glass];

    UILabel *heading = [UILabel new];
    heading.text = @"FLEX-CN · 汉化说明";
    heading.textColor = UIColor.blackColor;
    heading.font = [UIFont systemFontOfSize:21.0 weight:UIFontWeightSemibold];
    heading.textAlignment = NSTextAlignmentCenter;
    heading.numberOfLines = 0;
    [heading setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
    heading.accessibilityTraits |= UIAccessibilityTraitHeader;

    UILabel *body = [UILabel new];
    body.translatesAutoresizingMaskIntoConstraints = NO;
    body.text = @"本项目基于 FLEX（FLEXTool/FLEX）开源项目，由 FLEX-CN 提供简体中文汉化。\n\n保留原版可视化调试功能，仅供自用或经明确授权的应用开发调试。请勿冒充官方或倒卖免费汉化版本，分发须遵循上游许可证。";
    body.textColor = UIColor.blackColor;
    body.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    body.numberOfLines = 0;
    [body setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
    if (@available(iOS 10.0, *)) {
        body.adjustsFontForContentSizeCategory = YES;
    }

    UIScrollView *bodyScroll = [UIScrollView new];
    bodyScroll.translatesAutoresizingMaskIntoConstraints = NO;
    bodyScroll.alwaysBounceVertical = NO;
    bodyScroll.showsHorizontalScrollIndicator = NO;
    [bodyScroll addSubview:body];
    NSLayoutConstraint *naturalBodyHeight = [bodyScroll.heightAnchor constraintEqualToAnchor:body.heightAnchor];
    naturalBodyHeight.priority = UILayoutPriorityDefaultHigh;

    UIButton *dismiss = [UIButton buttonWithType:UIButtonTypeSystem];
    [dismiss setTitle:@"知道了" forState:UIControlStateNormal];
    [dismiss setTitleColor:UIColor.blackColor forState:UIControlStateNormal];
    dismiss.tintColor = UIColor.blackColor;
    dismiss.titleLabel.font = [UIFont systemFontOfSize:17.0 weight:UIFontWeightSemibold];
    dismiss.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.58];
    dismiss.layer.cornerRadius = 16.0;
    dismiss.layer.borderWidth = 1.0;
    dismiss.layer.borderColor = [UIColor colorWithWhite:0.0 alpha:0.08].CGColor;
    [dismiss addTarget:self action:@selector(dismissNotice) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[heading, bodyScroll, dismiss]];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    stack.axis = UILayoutConstraintAxisVertical;
    stack.alignment = UIStackViewAlignmentFill;
    stack.spacing = 16.0;
    [glass.contentView addSubview:stack];

    UILayoutGuide *guide = self.view.layoutMarginsGuide;
    if (@available(iOS 11.0, *)) {
        guide = self.view.safeAreaLayoutGuide;
    }
    NSLayoutConstraint *preferredWidth = [shadowHost.widthAnchor constraintEqualToAnchor:guide.widthAnchor constant:-36.0];
    preferredWidth.priority = UILayoutPriorityDefaultHigh;
    [NSLayoutConstraint activateConstraints:@[
        [shadowHost.centerXAnchor constraintEqualToAnchor:guide.centerXAnchor],
        [shadowHost.centerYAnchor constraintEqualToAnchor:guide.centerYAnchor],
        [shadowHost.leadingAnchor constraintGreaterThanOrEqualToAnchor:guide.leadingAnchor constant:18.0],
        [shadowHost.trailingAnchor constraintLessThanOrEqualToAnchor:guide.trailingAnchor constant:-18.0],
        [shadowHost.topAnchor constraintGreaterThanOrEqualToAnchor:guide.topAnchor constant:12.0],
        [shadowHost.bottomAnchor constraintLessThanOrEqualToAnchor:guide.bottomAnchor constant:-12.0],
        [shadowHost.widthAnchor constraintLessThanOrEqualToConstant:390.0],
        preferredWidth,
        [glass.leadingAnchor constraintEqualToAnchor:shadowHost.leadingAnchor],
        [glass.trailingAnchor constraintEqualToAnchor:shadowHost.trailingAnchor],
        [glass.topAnchor constraintEqualToAnchor:shadowHost.topAnchor],
        [glass.bottomAnchor constraintEqualToAnchor:shadowHost.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:glass.contentView.leadingAnchor constant:22.0],
        [stack.trailingAnchor constraintEqualToAnchor:glass.contentView.trailingAnchor constant:-22.0],
        [stack.topAnchor constraintEqualToAnchor:glass.contentView.topAnchor constant:24.0],
        [stack.bottomAnchor constraintEqualToAnchor:glass.contentView.bottomAnchor constant:-20.0],
        [body.leadingAnchor constraintEqualToAnchor:bodyScroll.leadingAnchor],
        [body.trailingAnchor constraintEqualToAnchor:bodyScroll.trailingAnchor],
        [body.topAnchor constraintEqualToAnchor:bodyScroll.topAnchor],
        [body.bottomAnchor constraintEqualToAnchor:bodyScroll.bottomAnchor],
        [body.widthAnchor constraintEqualToAnchor:bodyScroll.widthAnchor],
        [bodyScroll.heightAnchor constraintGreaterThanOrEqualToConstant:24.0],
        naturalBodyHeight,
        [dismiss.heightAnchor constraintGreaterThanOrEqualToConstant:48.0]
    ]];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.dismissTimerStarted) return;
    self.dismissTimerStarted = YES;

    __weak FLEXCNLocalizationNoticeController *weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weakSelf dismissNotice];
    });
}

- (void)dismissNotice {
    if (self.presentingViewController && !self.isBeingDismissed && !self.presentedViewController) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}

@end

@interface FLEXGlobalsViewController ()
/// Only displayed sections of the table view; empty sections are purged from this array.
@property (nonatomic) NSArray<FLEXGlobalsSection *> *sections;
/// Every section in the table view, regardless of whether or not a section is empty.
@property (nonatomic, readonly) NSArray<FLEXGlobalsSection *> *allSections;
@property (nonatomic, readonly) BOOL manuallyDeselectOnAppear;
@end

@implementation FLEXGlobalsViewController
@dynamic sections, allSections;

#pragma mark - Initialization

+ (NSString *)globalsTitleForSection:(FLEXGlobalsSectionKind)section {
    switch (section) {
        case FLEXGlobalsSectionCustom:
            return @"自定义工具";
        case FLEXGlobalsSectionProcessAndEvents:
            return @"进程与事件";
        case FLEXGlobalsSectionAppShortcuts:
            return @"应用快捷入口";
        case FLEXGlobalsSectionMisc:
            return @"其他";

        default:
            @throw NSInternalInconsistencyException;
    }
}

+ (FLEXGlobalsEntry *)globalsEntryForRow:(FLEXGlobalsRow)row {
    switch (row) {
        case FLEXGlobalsRowAppKeychainItems:
            return [FLEXKeychainViewController flex_concreteGlobalsEntry:row];
        case FLEXGlobalsRowPushNotifications:
            return [FLEXAPNSViewController flex_concreteGlobalsEntry:row];
        case FLEXGlobalsRowAddressInspector:
            return [FLEXAddressExplorerCoordinator flex_concreteGlobalsEntry:row];
        case FLEXGlobalsRowBrowseRuntime:
            return [FLEXObjcRuntimeViewController flex_concreteGlobalsEntry:row];
        case FLEXGlobalsRowLiveObjects:
            return [FLEXLiveObjectsController flex_concreteGlobalsEntry:row];
        case FLEXGlobalsRowCookies:
            return [FLEXCookiesViewController flex_concreteGlobalsEntry:row];
        case FLEXGlobalsRowBrowseBundle:
        case FLEXGlobalsRowBrowseContainer:
            return [FLEXFileBrowserController flex_concreteGlobalsEntry:row];
        case FLEXGlobalsRowSystemLog:
            return [FLEXSystemLogViewController flex_concreteGlobalsEntry:row];
        case FLEXGlobalsRowNetworkHistory:
            return [FLEXNetworkMITMViewController flex_concreteGlobalsEntry:row];
        case FLEXGlobalsRowKeyWindow:
        case FLEXGlobalsRowRootViewController:
        case FLEXGlobalsRowProcessInfo:
        case FLEXGlobalsRowAppDelegate:
        case FLEXGlobalsRowUserDefaults:
        case FLEXGlobalsRowMainBundle:
        case FLEXGlobalsRowApplication:
        case FLEXGlobalsRowMainScreen:
        case FLEXGlobalsRowCurrentDevice:
        case FLEXGlobalsRowPasteboard:
        case FLEXGlobalsRowURLSession:
        case FLEXGlobalsRowURLCache:
        case FLEXGlobalsRowNotificationCenter:
        case FLEXGlobalsRowMenuController:
        case FLEXGlobalsRowFileManager:
        case FLEXGlobalsRowTimeZone:
        case FLEXGlobalsRowLocale:
        case FLEXGlobalsRowCalendar:
        case FLEXGlobalsRowMainRunLoop:
        case FLEXGlobalsRowMainThread:
        case FLEXGlobalsRowOperationQueue:
            return [FLEXObjectExplorerFactory flex_concreteGlobalsEntry:row];
        
        case FLEXGlobalsRowCount: break;
    }
    
    @throw [NSException
        exceptionWithName:NSInternalInconsistencyException
        reason:@"Missing globals case in switch" userInfo:nil
    ];
}

+ (NSArray<FLEXGlobalsSection *> *)defaultGlobalSections {
    static NSMutableArray<FLEXGlobalsSection *> *sections = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSDictionary<NSNumber *, NSArray<FLEXGlobalsEntry *> *> *rowsBySection = @{
            @(FLEXGlobalsSectionProcessAndEvents) : @[
                [self globalsEntryForRow:FLEXGlobalsRowNetworkHistory],
                [self globalsEntryForRow:FLEXGlobalsRowSystemLog],
                [self globalsEntryForRow:FLEXGlobalsRowProcessInfo],
                [self globalsEntryForRow:FLEXGlobalsRowLiveObjects],
                [self globalsEntryForRow:FLEXGlobalsRowAddressInspector],
                [self globalsEntryForRow:FLEXGlobalsRowBrowseRuntime],
            ],
            @(FLEXGlobalsSectionAppShortcuts) : @[
                [self globalsEntryForRow:FLEXGlobalsRowBrowseBundle],
                [self globalsEntryForRow:FLEXGlobalsRowBrowseContainer],
                [self globalsEntryForRow:FLEXGlobalsRowMainBundle],
                [self globalsEntryForRow:FLEXGlobalsRowUserDefaults],
                [self globalsEntryForRow:FLEXGlobalsRowAppKeychainItems],
                [self globalsEntryForRow:FLEXGlobalsRowPushNotifications],
                [self globalsEntryForRow:FLEXGlobalsRowApplication],
                [self globalsEntryForRow:FLEXGlobalsRowAppDelegate],
                [self globalsEntryForRow:FLEXGlobalsRowKeyWindow],
                [self globalsEntryForRow:FLEXGlobalsRowRootViewController],
                [self globalsEntryForRow:FLEXGlobalsRowCookies],
            ],
            @(FLEXGlobalsSectionMisc) : @[
                [self globalsEntryForRow:FLEXGlobalsRowPasteboard],
                [self globalsEntryForRow:FLEXGlobalsRowMainScreen],
                [self globalsEntryForRow:FLEXGlobalsRowCurrentDevice],
                [self globalsEntryForRow:FLEXGlobalsRowURLSession],
                [self globalsEntryForRow:FLEXGlobalsRowURLCache],
                [self globalsEntryForRow:FLEXGlobalsRowNotificationCenter],
                [self globalsEntryForRow:FLEXGlobalsRowMenuController],
                [self globalsEntryForRow:FLEXGlobalsRowFileManager],
                [self globalsEntryForRow:FLEXGlobalsRowTimeZone],
                [self globalsEntryForRow:FLEXGlobalsRowLocale],
                [self globalsEntryForRow:FLEXGlobalsRowCalendar],
                [self globalsEntryForRow:FLEXGlobalsRowMainRunLoop],
                [self globalsEntryForRow:FLEXGlobalsRowMainThread],
                [self globalsEntryForRow:FLEXGlobalsRowOperationQueue],
            ]
        };

        sections = [NSMutableArray array];
        for (FLEXGlobalsSectionKind i = FLEXGlobalsSectionCustom + 1; i < FLEXGlobalsSectionCount; ++i) {
            NSString *title = [self globalsTitleForSection:i];
            [sections addObject:[FLEXGlobalsSection title:title rows:rowsBySection[@(i)]]];
        }
    });
    
    return sections;
}


#pragma mark - Overrides

- (void)viewDidLoad {
    [super viewDidLoad];

    self.title = @"💪  FLEX 调试工具";
    self.showsSearchBar = YES;
    self.searchBarDebounceInterval = kFLEXDebounceInstant;
    self.navigationItem.backBarButtonItem = [UIBarButtonItem flex_backItemWithTitle:@"返回"];
    
    _manuallyDeselectOnAppear = NSProcessInfo.processInfo.operatingSystemVersion.majorVersion < 10;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    [self disableToolbar];
    
    if (self.manuallyDeselectOnAppear) {
        [self.tableView deselectRowAtIndexPath:self.tableView.indexPathForSelectedRow animated:YES];
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];

    static BOOL didShowLocalizationNotice = NO;
    if (didShowLocalizationNotice || !self.view.window || self.presentedViewController ||
        (self.navigationController && self.navigationController.visibleViewController != self)) {
        return;
    }

    FLEXCNLocalizationNoticeController *notice = [FLEXCNLocalizationNoticeController new];
    notice.modalPresentationStyle = UIModalPresentationOverFullScreen;
    notice.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    didShowLocalizationNotice = YES;
    [self presentViewController:notice animated:YES completion:nil];
}

- (NSArray<FLEXGlobalsSection *> *)makeSections {
    NSMutableArray<FLEXGlobalsSection *> *sections = [NSMutableArray array];
    // Do we have custom sections to add?
    if (FLEXManager.sharedManager.userGlobalEntries.count) {
        NSString *title = [[self class] globalsTitleForSection:FLEXGlobalsSectionCustom];
        FLEXGlobalsSection *custom = [FLEXGlobalsSection
            title:title
            rows:FLEXManager.sharedManager.userGlobalEntries
        ];
        [sections addObject:custom];
    }

    [sections addObjectsFromArray:[self.class defaultGlobalSections]];

    return sections;
}

@end
