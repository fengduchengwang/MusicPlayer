//
//  HaoNavigationController.m
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "BaseNavigationController.h"
#import "BaseTabBarController.h"

@implementation BaseNavigationController

- (id)initWithRootViewController:(UIViewController *)rootViewController{
    self = [super initWithRootViewController:rootViewController];
    if (self) {
        [[UINavigationBar appearance] setTranslucent:NO];
        [[UINavigationBar appearance] setTintColor:[UIColor blackColor]];
        [[UINavigationBar appearance] setBarTintColor:UIColor.whiteColor];
        [[UINavigationBar appearance] setShadowImage:[[UIImage alloc]init]];//去掉导航栏下方边界线
        [self.navigationBar setTitleTextAttributes:@{NSForegroundColorAttributeName:[UIColor blackColor], NSFontAttributeName:FONT_BOLD(17)}];
    }
    return self;
}

@end
