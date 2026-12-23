//
//  BaseButton.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, NLButtonType) {
    NLButtonTypeNormal = 0,
    NLButtonTypeDisable,
    NLButtonTypeBorder,
    NLButtonTypeSimple,
};

@interface BaseButton : UIButton

@property (nonatomic, copy) NSString *title;
@property (nonatomic, assign) NLButtonType type;
@property (nonatomic, strong) CAGradientLayer *gradient;

- (id)initWithFrame:(CGRect)frame;
- (id)initWithFrame:(CGRect)frame title:(NSString *)title;
- (void)setTitle:(NSString *)title;
@end

NS_ASSUME_NONNULL_END
