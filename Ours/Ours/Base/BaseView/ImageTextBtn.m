//
//  ImageTextBtn.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "ImageTextBtn.h"

@implementation ImageTextBtn

- (id)initWithFrame:(CGRect)frame title:(NSString *)title  color:(UIColor *)color  font:(CGFloat)font icon:(NSString *)icon {
    self = [super initWithFrame:frame];
    if (self) {
        self.titleLabel.font = FONT(font);
        [self setTitle:title forState:UIControlStateNormal];
        [self setTitleColor:color forState:UIControlStateNormal];
        [self setImage:ImageWithName(icon) forState:UIControlStateNormal];
        self.type = NLHaoBtnType1;
    }
    return self;
}

- (void)setType:(NLHaoBtnType)type {
    if (type == NLHaoBtnType1) {
        //默认样式
    }else if (type == NLHaoBtnType2) {
        self.contentHorizontalAlignment =UIControlContentHorizontalAlignmentLeft;
        self.contentVerticalAlignment = UIControlContentVerticalAlignmentCenter;
    }else if (type == NLHaoBtnType3) {
        self.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
        [self setTitleEdgeInsets:UIEdgeInsetsMake(0, -self.imageView.bounds.size.width, 0, self.imageView.bounds.size.width + 4)];
        [self setImageEdgeInsets:UIEdgeInsetsMake(0, self.titleLabel.bounds.size.width, 0, -self.titleLabel.bounds.size.width)];
    }else if (type == NLHaoBtnType4) {
        self.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
        [self setTitleEdgeInsets:UIEdgeInsetsMake(0, -self.imageView.bounds.size.width, 0, self.imageView.bounds.size.width + 4)];
        [self setImageEdgeInsets:UIEdgeInsetsMake(0, self.titleLabel.bounds.size.width, 0, -self.titleLabel.bounds.size.width)];
    }else if (type == NLHaoBtnType5) {
        [self setTitleEdgeInsets:UIEdgeInsetsMake(self.frame.size.height/2, (self.frame.size.width-self.titleLabel.intrinsicContentSize.width)/2-self.imageView.frame.size.width, 0, (self.frame.size.width-self.titleLabel.intrinsicContentSize.width)/2)];
        [self setImageEdgeInsets:UIEdgeInsetsMake(0, (self.frame.size.width-self.imageView.frame.size.width)/2, self.titleLabel.intrinsicContentSize.height, (self.frame.size.width-self.imageView.frame.size.width)/2)];
    }else if (type == NLHaoBtnType6) {
        [self setTitleEdgeInsets:UIEdgeInsetsMake(self.frame.size.height/2, (self.frame.size.width-self.titleLabel.intrinsicContentSize.width)/2-self.imageView.frame.size.width, -5, (self.frame.size.width-self.titleLabel.intrinsicContentSize.width)/2)];
        [self setImageEdgeInsets:UIEdgeInsetsMake(-5, (self.frame.size.width-self.imageView.frame.size.width)/2, self.titleLabel.intrinsicContentSize.height, (self.frame.size.width-self.imageView.frame.size.width)/2)];
    }else if (type == NLHaoBtnType7) {
        self.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        [self setTitleEdgeInsets:UIEdgeInsetsMake(0, -self.imageView.bounds.size.width, 0, self.imageView.bounds.size.width + 4)];
        [self setImageEdgeInsets:UIEdgeInsetsMake(0, self.titleLabel.bounds.size.width, 0, -self.titleLabel.bounds.size.width)];
    }else if (type == NLHaoBtnType8) {
        self.contentHorizontalAlignment =UIControlContentHorizontalAlignmentRight;
        self.contentVerticalAlignment = UIControlContentVerticalAlignmentCenter;
    }else if (type == NLHaoBtnType9) {
        self.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        [self setTitleEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
        [self setImageEdgeInsets:UIEdgeInsetsMake(0, self.width - self.titleLabel.bounds.size.width - self.imageView.bounds.size.width - 8 -LeftMargin, 0, 0)];
    }
    _type = type;
}

- (void)setTitle:(NSString *)title {
    [self setTitle:title forState:UIControlStateNormal];
    self.type = _type;
    _title = title;
}

@end
