//
//  BaseButton.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "BaseButton.h"

@interface BaseButton ()

@end

@implementation BaseButton

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self loadUI];
    }
    return self;
}

- (id)initWithFrame:(CGRect)frame title:(NSString *)title {
    self = [super initWithFrame:frame];
    if (self) {
        [self loadUI];
        self.title = title;
    }
    return self;
}

- (void)loadUI {
    [self showRadius:self.height/2];
    self.titleLabel.font = FONT(15);
    self.type = NLButtonTypeNormal;
}

- (CAGradientLayer *)gradient {
    if (!_gradient) {
        _gradient = [CAGradientLayer layer];
        _gradient.frame = self.bounds;
        _gradient.colors = @[(id)MainColor.CGColor, (id)COLOR(255, 133, 133).CGColor];
        _gradient.startPoint = CGPointMake(0, 0);
        _gradient.endPoint = CGPointMake(1, 0);
    }
    return _gradient;
}

- (void)setTitle:(NSString *)title {
    [self setTitle:title forState:UIControlStateNormal];
    _title = title;
}

- (void)setType:(NLButtonType)type {
    self.alpha = 1;
    self.enabled = YES;
    self.layer.borderWidth = 0;
    if (type == NLButtonTypeNormal) {
        [self setTitleColor:TextBlackColor forState:UIControlStateNormal];
        self.gradient.colors = @[(id)MainColor.CGColor, (id)MainColor.CGColor];
        [self.layer insertSublayer:self.gradient atIndex:0];
    }else if (type == NLButtonTypeDisable) {
        self.enabled = NO;
        [self setTitleColor:TextBlackColor forState:UIControlStateNormal];
        [self.layer insertSublayer:self.gradient atIndex:0];
        self.alpha = 0.35;
    }else if (type == NLButtonTypeBorder) {
        [self setTitleColor:MainColor forState:UIControlStateNormal];
        self.layer.borderColor = MainColor.CGColor;
        self.layer.borderWidth = 0.5;
        [self.gradient removeFromSuperlayer];
    }else if (type == NLButtonTypeSimple) {
        [self.gradient removeFromSuperlayer];
        [self setTitleColor:MainColor forState:UIControlStateNormal];
    }
    _type = type;
}

@end
