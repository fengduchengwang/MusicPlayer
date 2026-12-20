//
//  ADView.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ADView : UIView
+ (void)checkStatus;
+ (BOOL)imageDidLoad;
- (void)show;
- (void)hide;
@end

NS_ASSUME_NONNULL_END
