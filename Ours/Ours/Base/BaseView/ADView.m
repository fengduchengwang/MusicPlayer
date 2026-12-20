//
//  ADView.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "ADView.h"

#define ImageUrlKey @"ADImageUrlKey"
#define ImageDataKey @"ADImageDataKey"
#define ImageJumpUrlKey @"ADImageJumpUrlKey"

@interface ADView ()
@property (nonatomic, weak) NSTimer *timer;
@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UIButton *closeBtn;
@property (nonatomic, assign) NSInteger countdownTime;//倒计时结束时间
@end

@implementation ADView

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self loadUI];
    }
    return self;
}

- (void)loadUI {
    NSData *imageData = [CacheManager objectForKey:ImageDataKey];
    _imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, ScreenHeight)];
    _imageView.userInteractionEnabled = YES;
    _imageView.contentMode = UIViewContentModeScaleAspectFill;
    _imageView.image = [UIImage imageWithData:imageData];
    [_imageView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(enterTapClick:)]];
    [self addSubview:_imageView];
    
    _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _closeBtn.frame = CGRectMake(ScreenWidth - 90, StatusBarHeight + 20, 70, 24);
    _closeBtn.titleLabel.font = FONT(12);
    _closeBtn.backgroundColor = LineGrayColor;
    [_closeBtn setTitle:@"跳过 3s" forState:UIControlStateNormal];
    [_closeBtn setTitleColor:TextBlackColor forState:UIControlStateNormal];
    [_closeBtn addTarget:self action:@selector(hideBtn) forControlEvents:UIControlEventTouchUpInside];
    [_closeBtn showRadius:12];
    [self addSubview:_closeBtn];
    
    _countdownTime = 3;
    [self addTimer];
}

- (void)addTimer {
    [self cancelTimer];
    self.timer = [NSTimer scheduledTimerWithTimeInterval:1.f target:self selector:@selector(updateHeaderView) userInfo:nil repeats:YES];
    [[NSRunLoop currentRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
}

- (void)cancelTimer {
    [self.timer invalidate];
    self.timer = nil;
}

- (void)updateHeaderView {
    if (_countdownTime < 1) {
        [self cancelTimer];
        [self hide];
        return;
    }
    [_closeBtn setTitle:StrFormat(@"跳过 %lds", _countdownTime - 1) forState:UIControlStateNormal];
    _countdownTime--;
}

- (void)show {
    self.alpha = 1;
    [TopWindow addSubview:self];
}

- (void)enterTapClick:(UITapGestureRecognizer*)tap {
    NSString *url = [CacheManager stringValueForKey:ImageJumpUrlKey];
    if ([Tools isBlankString:url]) {
        return;
    }
    [VC showViewControllerWithName:BaseWebPage param:@{@"url":url, @"navigationBarHidden":@(YES)}];
    [self hide];
}

- (void)hideBtn {
    [self hide];
}

- (void)hide {
    [UIView animateWithDuration:0.5 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

+ (BOOL)imageDidLoad {
    NSString *key = [CacheManager stringValueForKey:ImageUrlKey];
    if ([Tools isBlankString:key]) {
        return NO;
    }else {
        return YES;
    }
}

+ (void)checkStatus {
    if ([Tools isBlankString:App.config.openScreenImageUrl]) {
        [CacheManager setString:@"" forKey:ImageUrlKey];
        return;
    }
    NSString *key = [CacheManager stringValueForKey:ImageUrlKey];
    if (![key isEqualToString:App.config.openScreenImageUrl]) {
        [self updateImage];
    }
}

+ (void)updateImage {
    App.config.openScreenImage = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    [App.config.openScreenImage sd_setImageWithURL:URLEncode(App.config.openScreenImageUrl) completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
        if (image.sd_imageData) {
            [CacheManager saveObject:image.sd_imageData forKey:ImageDataKey];
            [CacheManager setString:App.config.openScreenImageUrl forKey:ImageUrlKey];
            [CacheManager setString:App.config.openScreenJumpUrl forKey:ImageJumpUrlKey];
        }
    }];
}

@end
