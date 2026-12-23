//
//  UIImageView+Broken.h
//  Ours
//
//  Created by hao on 2023/4/23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIImageView (Broken)<CAAnimationDelegate>
- (void)broken;
@end

NS_ASSUME_NONNULL_END
