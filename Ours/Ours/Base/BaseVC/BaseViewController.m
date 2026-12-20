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
        CGFloat height = [self contentViewHeight];
        _contentView = [[BaseContentView alloc] initWithFrame:CGRectMake(0, self.navigationBarHidden ? 0 : NavigationBarHeight, ScreenWidth, height)];
        _contentView.contentSize = CGSizeMake(_contentView.width, _contentView.height + 1);
        _contentView.backgroundColor = BGColor;
        _contentView.userInteractionEnabled = YES;
        _contentView.showsVerticalScrollIndicator = NO;
        self.contentView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
    return _contentView;
}

- (CGFloat)contentViewHeight{
    CGFloat height = ScreenHeight;
    if (!self.navigationBarHidden) {
        height -= NavigationBarHeight;
    }
    if (self.tabBarController) {
        height -= TabBarHeight;
    }
    return height;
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
