//
//  ThirdTool.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "ThirdTool.h"

@implementation ThirdTool
// 分享平台初始化
+ (void)shareRegister{

    //设置SDWebImage缓存限制大小
    [SDImageCache sharedImageCache].config.maxDiskSize = 1024 * 1024 * 500;
    [self ThirdPartyConfigureInIQKeyboardManager];
}

//  设置配置    第三方键盘
+ (void)ThirdPartyConfigureInIQKeyboardManager
{
    IQKeyboardManager *manager = [IQKeyboardManager sharedManager];
    manager.enable = YES;
    manager.shouldResignOnTouchOutside = YES;
    manager.shouldToolbarUsesTextFieldTintColor = YES;
    manager.enableAutoToolbar = YES;
}

@end
