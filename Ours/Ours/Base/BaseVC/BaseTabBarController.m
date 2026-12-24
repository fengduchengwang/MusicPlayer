//
//  HaoTabBarController.m
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "BaseTabBarController.h"
#import "HomeVC.h"
#import "LikeVC.h"
#import "SearchVC.h"
#import "PlayerVC.h"
#import "UserVC.h"

@interface BaseTabBarController ()
@end

@implementation BaseTabBarController

- (id)init{
    self = [super init];
    if (self) {
        [self createVC];
        [self configSuspend];
        [self.view addSubview:App.ball];
    }
    return self;
}

- (void)createVC{
    HomeVC *main = [[HomeVC alloc] init];
    main.navigationBarHidden = YES;
    LikeVC *like = [[LikeVC alloc] init];
    like.navigationBarHidden = NO;
    UserVC *user = [[UserVC alloc] init];
    user.navigationBarHidden = NO;
    self.viewControllers = @[main, like, user];
    NSArray *titleArray = @[@"音乐", @"收藏", @"我的"];
    NSArray *icons = @[@"tab_home_unselect", @"tab_music_unlike", @"tab_user_unselect"];
    NSArray *selecticons = @[@"tab_home", @"tab_music_like", @"tab_user"];
    for (int i = 0; i < titleArray.count; i ++) {
        
        UIImage *image = [ImageWithName(icons[i]) imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        UIImage *imageSelect = [ImageWithName(selecticons[i]) imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        
        UIViewController *controller = self.viewControllers[i];
        controller.tabBarItem = [[UITabBarItem alloc] initWithTitle:titleArray[i] image:image selectedImage:imageSelect];
    }
    self.tabBar.tintColor = MainColor;
    self.tabBar.unselectedItemTintColor = COLOR(98, 98, 98);
    self.navigationItem.backBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"" style:UIBarButtonItemStylePlain target:nil action:nil];
    // 新版悬浮栏保留系统的透明背景和滚动边缘效果。
    if (@available(iOS 26.0, *)) return;
    UITabBarAppearance *appearance = [UITabBarAppearance new];
    [appearance configureWithOpaqueBackground];
    appearance.backgroundColor = COLOR(247, 252, 255);
    appearance.shadowColor = LineGrayColor;
    self.tabBar.standardAppearance = appearance;
    self.tabBar.scrollEdgeAppearance = appearance;
}

- (void)setSelectedIndex:(NSUInteger)selectedIndex param:(NSDictionary *)dic {
    if (selectedIndex < self.viewControllers.count) [super setSelectedIndex:selectedIndex];
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    if([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.delegate = self;
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [App.ball setPlayStatus:PlayVC.isPlaying];
}

- (void)configSuspend {
    kWeakself;
    App.ball.positionChanged = ^{
        [weakSelf.selectedViewController.viewIfLoaded setNeedsLayout];
    };
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(enterForeGround:) name:UIApplicationWillEnterForegroundNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicStartPlay:) name:@"MusicChanged" object:nil];
    
    [PlayVC restoreQueue];
}

- (void)enterForeGround:(NSNotificationCenter *)notification{
    [App.ball setPlayStatus:PlayVC.isPlaying];
}

- (void)musicStartPlay:(NSNotificationCenter *)notification{
    [App.ball setPlaySinger:PlayVC.playingMusic];
    [self.selectedViewController.viewIfLoaded setNeedsLayout];
    [App.ball setPlayStatus:PlayVC.isPlaying];
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer*)gestureRecognizer {
    return NO;
}

- (void)tabBar:(UITabBar *)tabBar didSelectItem:(UITabBarItem *)item {
    [Tools shake];
}

@end
