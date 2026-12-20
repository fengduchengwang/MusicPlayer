//
//  BaseViewController.h
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NavigationBar.h"
#import "BaseContentView.h"

typedef NS_ENUM(NSInteger, VCLifeCycle) {
    VCLifeCycleInit = 1,
    VCLifeCycleLoadView,
    VCLifeCycleViewDidLoad,
    VCLifeCycleViewWillAppear,
    VCLifeCycleViewDidAppear,
    VCLifeCycleViewWillDisappear,
    VCLifeCycleViewDidDisappear,
    VCLifeCycleDealloc,
};

@interface BaseViewController : UIViewController
@property (nonatomic, strong) BaseContentView *contentView; //容器View代替self.view
@property (nonatomic, strong) NSDictionary *paramDic;       // 传递参数用
@property (nonatomic, assign) BOOL navigationBarHidden;     // 是否隐藏导航栏
@property (nonatomic, strong) NavigationBar *navBar;        //自定义导航栏
@property (nonatomic, assign) VCLifeCycle lifeCycle;        // 生命周期状态

- (void)backBtnClick:(UIButton *)btn;

@end
