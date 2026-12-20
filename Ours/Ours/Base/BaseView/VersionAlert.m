//
//  VersionAlert.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "VersionAlert.h"

@interface VersionAlert ()
@property (nonatomic ,copy) NSString *describe;
@property (nonatomic ,copy) NSString *version;
@property (nonatomic ,copy) NSString *downloadUrl;
@property (nonatomic ,assign) BOOL forceUpdate;
@property (nonatomic ,strong) UIScrollView *bgScrollView;
@end

@implementation VersionAlert

- (id)initWithDic:(NSMutableDictionary *)dic {
    self = [super init];
    if (self) {
        self.version = dic[@"versionName"];
        self.describe = dic[@"describe"];
        self.downloadUrl = dic[@"downloadUrl"];
        self.forceUpdate = [dic[@"forceUpgrade"] boolValue];
        [self loadUI];
    }
    return self;
}

- (void)loadUI {
    self.frame = CGRectMake(0, 0, ScreenWidth, ScreenHeight);
    UIButton* bgGrayView = [UIButton buttonWithType:UIButtonTypeCustom];
    bgGrayView.frame = self.frame;
    bgGrayView.backgroundColor = [UIColor blackColor];
    bgGrayView.alpha = 0.3;
    [bgGrayView addTarget:self action:@selector(bgBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:bgGrayView];
    
    CGFloat alertWidth = ScreenWidth - 100;
    CGFloat alertHeight = WScale*304 ;
    
    UIView *alertView = [[UIView alloc] initWithFrame:CGRectMake(50, (ScreenHeight - alertHeight)/2, alertWidth, alertHeight)];
    alertView.backgroundColor = ClearColor;
    [self addSubview:alertView];
    
    UIImageView *bgImageV = [[UIImageView alloc]initWithImage:ImageWithName(@"ic_version")];
    bgImageV.frame = CGRectMake(0, 0, alertWidth, alertHeight);
    [alertView addSubview:bgImageV];
    
    UIImageView *VersionLogoV = [[UIImageView alloc]initWithImage:ImageWithName(@"version_title_logo")];
    VersionLogoV.frame = CGRectMake(24, LeftMargin, 120, WScale*25);
    [alertView addSubview:VersionLogoV];
    
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(VersionLogoV.right + 9, LeftMargin, 48, 15)];
    titleLabel.centerY = VersionLogoV.centerY + 2;
    titleLabel.text = StrFormat(@"v%@", NotNull(self.version));
    titleLabel.textColor = UIColor.whiteColor;
    titleLabel.backgroundColor = TextBlackColor;
    titleLabel.layer.cornerRadius = 8.0f;
    titleLabel.layer.masksToBounds = YES;
    titleLabel.font = FONT(12);
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [alertView addSubview:titleLabel];
    
    _bgScrollView = [[UIScrollView alloc]initWithFrame:CGRectMake(24,VersionLogoV.bottom + 35,alertWidth - 24*2, alertHeight - 125)];
    [alertView addSubview:_bgScrollView];
    
    UILabel *descLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 5, _bgScrollView.width, 30)];
    descLabel.text = self.describe;
    descLabel.textColor = TextGrayColor;
    descLabel.font = FONT(14);
    descLabel.numberOfLines = 0;
    descLabel.textAlignment = NSTextAlignmentLeft;
    [descLabel sizeToFit];
    [_bgScrollView addSubview:descLabel];
    
    _bgScrollView.contentSize = CGSizeMake(alertWidth - 2*24, descLabel.size.height);
    if (self.forceUpdate) {
        UIButton *sureBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        sureBtn.titleLabel.font = FONT_BOLD(15);
        sureBtn.frame = CGRectMake(0, alertHeight - 50, 96, 30);
        sureBtn.centerX = alertView.width/2;
        [sureBtn setTitle:@"立即更新" forState:UIControlStateNormal];
        [sureBtn setTitleColor:TextBlackColor forState:UIControlStateNormal];
        sureBtn.backgroundColor = MainColor;
        sureBtn.layer.cornerRadius = 16;
        sureBtn.layer.masksToBounds = YES;
        [sureBtn addTarget:self action:@selector(sureBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        [alertView addSubview:sureBtn];
        return;
    }
        
    UIButton *sureBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    sureBtn.titleLabel.font = FONT_BOLD(15);
    sureBtn.frame = CGRectMake(alertWidth/2, alertHeight - 50, 96, 30);
    sureBtn.centerX = alertView.width/2;
    [sureBtn setTitle:@"立即更新" forState:UIControlStateNormal];
    [sureBtn setTitleColor:TextBlackColor forState:UIControlStateNormal];
    [sureBtn addTarget:self action:@selector(sureBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    sureBtn.backgroundColor = MainColor;
    sureBtn.layer.cornerRadius = 16;
    sureBtn.layer.masksToBounds = YES;
    [alertView addSubview:sureBtn];
    
    UIButton *cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    cancelBtn.frame = CGRectMake(0, alertView.bottom + 24, 38, 38);
    cancelBtn.centerX = self.width/2;
    [cancelBtn setBackgroundImage:ImageWithName(@"version_cancel") forState:UIControlStateNormal];
    [cancelBtn addTarget:self action:@selector(cancelBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:cancelBtn];
}

- (void)show {
    self.alpha = 1;
    [TopWindow addSubview:self];
}

- (void)bgBtnClick:(UIButton *)btn {
    
}

- (void)sureBtnClick:(UIButton *)btn {
    if (self.downloadUrl.length == 0) {
        [self hide];
        return;
    }
    if (self.sureBlock) {
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:NotNull(self.downloadUrl)] options:@{} completionHandler:nil];
        self.sureBlock();
    }
    if (self.forceUpdate) {
        return;
    }
    [self hide];
}

- (void)cancelBtnClick:(UIButton *)btn {
    if (self.cancelBlock) {
        self.cancelBlock();
    }
    [self hide];
}

- (void)hide {
    [UIView animateWithDuration:0.3 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

@end
