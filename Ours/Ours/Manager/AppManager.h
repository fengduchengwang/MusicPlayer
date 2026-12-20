//
//  AppManager.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "UserModel.h"
#import "StatusModel.h"
#import "DeviceModel.h"
#import "ConfigModel.h"
#import "SuspendView.h"

NS_ASSUME_NONNULL_BEGIN

#define App    [AppManager sharedAppManager]

@interface AppManager : NSObject

@property (nonatomic, strong) UserModel *user;
@property (nonatomic, strong) StatusModel *status;
@property (nonatomic, strong) DeviceModel *device;
@property (nonatomic, strong) ConfigModel *config;

@property (nonatomic, strong) NSString *musicPath;
@property (nonatomic, strong) NSString *lrcPath;
@property (nonatomic, strong) NSString *imagePath;
@property (nonatomic, strong) NSString *videoPath;
@property (nonatomic, strong) NSString *audioPath;
@property (nonatomic, strong) SuspendView *ball;
@property (nonatomic, assign) BOOL willStop;
SINGLETON_H(AppManager)

@end

NS_ASSUME_NONNULL_END
