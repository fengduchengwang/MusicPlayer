//
//  AppManager.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "AppManager.h"
#import "PlayerVC.h"

@implementation AppManager

SINGLETON_M(AppManager)

- (id)init{
    self = [super init];
    if (self) {
        self.user = [[UserModel alloc] init];
        self.status = [[StatusModel alloc] init];
        self.device = [[DeviceModel alloc] init];
        self.config = [[ConfigModel alloc] init];
        self.musicPath = [NSString stringWithFormat:@"%@/Documents/music/",NSHomeDirectory()];
        self.lrcPath = [NSString stringWithFormat:@"%@/Documents/lrc/",NSHomeDirectory()];
        self.imagePath = [NSString stringWithFormat:@"%@/Documents/image/",NSHomeDirectory()];
        self.videoPath = [NSString stringWithFormat:@"%@/Documents/video/",NSHomeDirectory()];
        self.audioPath = [NSString stringWithFormat:@"%@/Documents/audio/",NSHomeDirectory()];
    }
    return self;
}

- (SuspendView *)ball {
    if (!_ball) {
        _ball = [[SuspendView alloc] initWithFrame:CGRectMake(ScreenWidth - 120, ScreenHeight - 120 - TabBarHeight - 20, 120, 120)];
        _ball.clickBlock = ^{
            [VC.topViewController.navigationController pushViewController:PlayVC animated:YES];
        };
    }
    return _ball;
}

@end
