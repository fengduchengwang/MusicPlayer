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
        
        UITabBarItem *item = self.tabBar.items[i];
        UIImage *image = [ImageWithName(icons[i]) imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        UIImage *imageSelect = [ImageWithName(selecticons[i]) imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        
        item = [item initWithTitle:titleArray[i]
                             image:image
                     selectedImage:imageSelect];
    }
    [[UITabBarItem appearance] setTitleTextAttributes:@{NSForegroundColorAttributeName:COLOR(98, 98, 98)} forState:UIControlStateNormal];
    [[UITabBarItem appearance] setTitleTextAttributes:@{NSForegroundColorAttributeName:MainColor} forState:UIControlStateSelected];
    [[UITabBar appearance] setShadowImage:[UIImage new]];
    [[UITabBar appearance] setBackgroundImage:[UIImage new]];
    self.tabBar.tintColor = COLOR(16, 16, 16);
    if (@available(iOS 10.0, *)) {
        self.tabBar.unselectedItemTintColor = COLOR(98, 98, 98);
    }
    self.navigationItem.backBarButtonItem = [[UIBarButtonItem alloc]initWithTitle:@"" style:UIBarButtonItemStylePlain target:self action:nil];
    [[UITabBar appearance] setBackgroundColor:[UIColor redColor]];

    //添加阴影
    self.tabBar.layer.shadowColor = BGColor.CGColor;
    self.tabBar.layer.shadowOffset = CGSizeMake(0, -5);
    self.tabBar.layer.shadowOpacity = 0.3;
    
    CGRect frame = self.tabBar.frame;
    frame.size.height = 100;
    frame.origin.y = self.view.frame.size.height - frame.size.height;
    self.tabBar.frame = frame;
    self.tabBar.backgroundColor = [UIColor whiteColor];
    self.tabBar.barStyle = UIBarStyleBlack;
    
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 100)];
    bgView.backgroundColor = COLORA(0, 153, 255, 0.03);
    [[UITabBar appearance] insertSubview:bgView atIndex:0];
}

- (void)setSelectedIndex:(NSUInteger)selectedIndex param:(NSDictionary *)dic {
    [super setSelectedIndex:selectedIndex];
}

- (void)viewDidAppear:(BOOL)animated{
    [Network updateNetWorkStatus];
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
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(enterForeGround:) name:UIApplicationWillEnterForegroundNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicStartPlay:) name:@"MusicChanged" object:nil];
    
    NSString *lastPlay = [CacheManager objectForKey:@"LastPlayingMusic"];
    if (!lastPlay) {
        NSArray *allIds = [MusicManager getAllMusicIds];
        if (allIds.count > 0) {
            lastPlay = allIds[0];
        }
    }
    [App.ball setPlayStatus:NO];
    [App.ball setPlaySinger:lastPlay];
    
    NSArray *musicIds = [CacheManager objectForKey:@"LastPlayMusicIds"];
    NSString *from = [CacheManager objectForKey:@"LastPlayFrom"];
    
    PlayVC.musicIds = musicIds;
    PlayVC.from = from;
    PlayVC.playingMusic = lastPlay;
    [PlayVC playOrPause];
}

- (void)enterForeGround:(NSNotificationCenter *)notification{
    [App.ball setPlayStatus:PlayVC.isPlaying];
}

- (void)musicStartPlay:(NSNotificationCenter *)notification{
    [App.ball setPlaySinger:PlayVC.playingMusic];
    [CacheManager saveObject:PlayVC.musicIds forKey:@"LastPlayMusicIds"];
    [CacheManager saveObject:PlayVC.from forKey:@"LastPlayFrom"];
    [CacheManager saveObject:PlayVC.playingMusic forKey:@"LastPlayingMusic"];
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer*)gestureRecognizer {
    return NO;
}

- (void)tabBar:(UITabBar *)tabBar didSelectItem:(UITabBarItem *)item {
    NSMutableArray *tabBarBtnArray = [NSMutableArray array];
    NSUInteger index = [tabBar.items indexOfObject:item];
    for (int i = 0 ;i < tabBar.subviews.count; i++ ) {
       UIView *tabBarButton = tabBar.subviews[i];
       if ([tabBarButton isKindOfClass:NSClassFromString(@"UITabBarButton")]) {
           [tabBarBtnArray addObject:tabBarButton];
       }
    }
    // 系统标签栏的子视图结构可能变化，找不到对应按钮时跳过动画。
    if (index >= tabBarBtnArray.count) {
        return;
    }
    UIView *tabBarButton = tabBarBtnArray[index];
    for (UIView *view in tabBarButton.subviews) {
        if ([view isKindOfClass:NSClassFromString(@"UITabBarSwappableImageView")]) {
            [self addAttentionAnimation:view];
        }
    }
}

- (void)addAttentionAnimation:(UIView *)view {
    CAKeyframeAnimation *scale = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale"];
    scale.values = @[@(0.2),@(1.2),@(0.9),@(1.1),@(1.0)];
    scale.calculationMode = kCAAnimationLinear;
    
    CAAnimationGroup *animationGroup = [CAAnimationGroup animation];
    animationGroup.animations = @[scale];
    animationGroup.duration = 0.5;
    [view.layer addAnimation:animationGroup forKey:nil];
    [self shake];
}

- (void)shake {
    [Tools shake];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
