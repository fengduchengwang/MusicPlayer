//
//  NormalAlert.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "NormalAlert.h"

@interface NormalAlert ()
@property (nonatomic, strong) UIView *alertView;
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIView *customView;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *content;
@property (nonatomic, copy) NSString *buttonDesc;
@end

@implementation NormalAlert

- (id)initWithTitle:(NSString *)title content:(NSString *)content buttonDesc:(NSString *)buttonDesc {
    self = [super init];
    if (self) {
        _title = title;
        _content = content;
        _buttonDesc = buttonDesc;
        self.backgroundColor = ClearColor;
        [self loadUI];
    }
    return self;
}

- (id)initWithCustomView:(UIView *)customView {
    self = [super init];
    if (self) {
        _customView = customView;
        self.backgroundColor = ClearColor;
        [self loadUI];
    }
    return self;
}


- (void)loadUI {
    self.frame = CGRectMake(0, 0, ScreenWidth, ScreenHeight);
    UIButton *bgGrayView = [UIButton buttonWithType:UIButtonTypeCustom];
    bgGrayView.frame = self.frame;
    bgGrayView.backgroundColor = [UIColor blackColor];
    bgGrayView.alpha = 0.7;
//    [bgGrayView addTarget:self action:@selector(bgBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:bgGrayView];
    
    if (_customView) {
        _customView.center = self.center;
        _alertView = _customView;
        [self addSubview:_alertView];
        return;
    }
    
    CGFloat alertWidth = ScreenWidth - 40*2;
    CGFloat alertHeight = 100;
    _alertView = [[UIView alloc]initWithFrame:CGRectMake(0, ScreenHeight - alertHeight, alertWidth, alertHeight)];
    _alertView.backgroundColor = [UIColor whiteColor];
    [self addSubview:_alertView];
    
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, alertWidth, 55)];
    title.text = _title;
    title.textColor = TextBlackColor;
    title.font = FONT_BOLD(17);
    title.textAlignment = NSTextAlignmentCenter;
    [_alertView addSubview:title];
    
    _scrollView = [[UIScrollView alloc]initWithFrame:CGRectMake(LeftMargin, 10 + title.bottom, alertWidth-2*LeftMargin, 0)];
    [_alertView addSubview:_scrollView];
    
    UILabel *contentLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, _scrollView.width, 16)];
    contentLabel.font = FONT(13);
    contentLabel.textColor = TextBlackColor;
    contentLabel.textAlignment = NSTextAlignmentLeft;
    contentLabel.numberOfLines = 0;
    [contentLabel setLineSpace:5 withText:_content];
    [contentLabel sizeToFit];
    [_scrollView addSubview:contentLabel];
    CGFloat contentHeight = MIN(contentLabel.height, ScreenHeight/2);
    _scrollView.height = contentHeight;
    _scrollView.contentSize = CGSizeMake(_scrollView.width, contentLabel.height);

    
    UIButton *bottomBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    bottomBtn.backgroundColor = TextBlackColor;
    bottomBtn.titleLabel.font = FONT(17);
    bottomBtn.frame = CGRectMake(50, _scrollView.bottom + 40, _alertView.width - 100, 45);
    [bottomBtn setTitle:NotNull(_buttonDesc) forState:UIControlStateNormal];
    [bottomBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [bottomBtn addTarget:self action:@selector(bottomBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [bottomBtn showRadius:bottomBtn.height/2];
    [_alertView addSubview:bottomBtn];
    
    _alertView.height = bottomBtn.bottom + 20;
    _alertView.centerX = ScreenWidth/2;
    _alertView.centerY = ScreenHeight/2;
    [_alertView showRadius:16];
}

- (void)bottomBtnClick {
    if (self.bottomTapBlock) {
        self.bottomTapBlock();
    }
    [self hide];
}

- (void)show {
    self.alpha = 1;
    [TopWindow addSubview:self];
    [self addAnimation];
}

- (void)addAnimation {
    CAKeyframeAnimation *scale = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale"];
    scale.values = @[@(0.1),@(1.1),@(0.9),@(1.0)];
    scale.calculationMode = kCAAnimationLinear;
    CAAnimationGroup *animationGroup = [CAAnimationGroup animation];
    animationGroup.animations = @[scale];
    animationGroup.duration = 0.5;
    [_alertView.layer addAnimation:animationGroup forKey:nil];
}

- (void)bgBtnClick:(UIButton *)btn {
    [self hide];
}

- (void)hide {
    [UIView animateWithDuration:0.3 animations:^{
        self.alpha = 0;
    }completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

@end

