//
//  NormalAlert.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NormalAlert : UIView
@property (nonatomic, copy) ReturnNoneBlock bottomTapBlock;
- (id)initWithTitle:(NSString *)title content:(NSString *)content buttonDesc:(NSString *)buttonDesc;
- (id)initWithCustomView:(UIView *)customView;
- (void)show;
- (void)hide;
@end
NS_ASSUME_NONNULL_END
