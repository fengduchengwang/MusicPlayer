//
//  BaseViewController.m
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "BaseViewController.h"

@interface BaseViewController () <UIGestureRecognizerDelegate>

@end

@implementation BaseViewController

- (id)init{
    self = [super init];
    if (self) {
        self.lifeCycle = VCLifeCycleInit;
    }
    return self;
}

- (void)loadView{
    [super loadView];
    self.lifeCycle = VCLifeCycleLoadView;
    [self.view addSubview:self.contentView];
}

- (BaseContentView *)contentView {
    if (!_contentView) {
        CGFloat top = self.navigationBarHidden ? 0 : NavigationBarHeight;
        _contentView = [[BaseContentView alloc] initWithFrame:CGRectMake(0, top, ScreenWidth, ScreenHeight - top)];
        _contentView.contentSize = CGSizeMake(_contentView.width, _contentView.height + 1);
        _contentView.backgroundColor = BGColor;
        _contentView.userInteractionEnabled = YES;
        _contentView.showsVerticalScrollIndicator = NO;
        self.contentView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
    return _contentView;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (!self.tabBarController) return;
    // 三个主页面延伸到屏幕底部，交给实际滚动的列表处理安全区。
    CGFloat top = self.navigationBarHidden ? 0 : CGRectGetMaxY(self.navBar.frame);
    self.contentView.frame = UIEdgeInsetsInsetRect(self.view.bounds, UIEdgeInsetsMake(top, 0, 0, 0));
    [self updatePlayerInset];
}

- (void)updatePlayerInset {
    UIScrollView *scroll = [self contentScrollViewForEdge:NSDirectionalRectEdgeBottom];
    if (!scroll.window) return;
    // 系统已处理 Tab 栏。仅当悬浮唱片遮住列表末尾时，额外留出滚动空间。
    UIView *player = App.ball;
    CGRect disc = [player convertRect:player.bounds toView:self.view];
    CGRect viewport = [scroll convertRect:scroll.bounds toView:self.view];
    CGFloat bottom = MIN(CGRectGetMaxY(self.view.safeAreaLayoutGuide.layoutFrame), CGRectGetMaxY(viewport));
    BOOL atBottom = !player.hidden && CGRectGetMaxY(disc) > bottom - CGRectGetHeight(disc);
    CGFloat extra = atBottom ? MAX(0, bottom - CGRectGetMinY(disc)) : 0;
    UIEdgeInsets insets = scroll.contentInset;
    if (insets.bottom != extra) {
        insets.bottom = extra;
        scroll.contentInset = insets;
    }
}

- (void)viewDidLoad{
    [super viewDidLoad];
    self.lifeCycle = VCLifeCycleViewDidLoad;
    self.navigationItem.backBarButtonItem = [[UIBarButtonItem alloc]initWithTitle:@"" style:UIBarButtonItemStylePlain target:self action:nil];
    self.navigationController.interactivePopGestureRecognizer.delegate = self;
    self.navigationController.interactivePopGestureRecognizer.enabled = YES;
    self.navBar.hidden = self.navigationBarHidden;
}

- (NavigationBar *)navBar {
    if (!_navBar) {
        _navBar = [[NavigationBar alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, NavigationBarHeight)];
        kWeakself;
        _navBar.leftBtnClick = ^{
            [weakSelf backBtnClick:nil];
        };
        
        [self.view addSubview:_navBar];
    }
    return _navBar;
}

- (void)setTitle:(NSString *)title {
    self.navBar.midView.text = title;
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    self.lifeCycle = VCLifeCycleViewWillAppear;
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    self.lifeCycle = VCLifeCycleViewDidAppear;
    
}

- (void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    self.lifeCycle = VCLifeCycleViewWillDisappear;
}

- (void)viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    self.lifeCycle = VCLifeCycleViewDidDisappear;
}

- (void)backBtnClick:(UIButton *)btn {
    [VC popViewController];
}

- (void)dealloc{
    self.lifeCycle = VCLifeCycleDealloc;
}

@end
