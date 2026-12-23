//
//  BaseTabBarController.h
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, TabIndex) {
    TabIndexHome = 0,
    TabIndexLike= 1,
    TabIndexUser,
};

@interface BaseTabBarController : UITabBarController <UIGestureRecognizerDelegate>
- (void)setSelectedIndex:(NSUInteger)selectedIndex param:(NSDictionary *)dic;
@end
