//
//  CountDownManager.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>

#define LoginCountDownNotification              @"LoginCountDownNotification"
#define BindPhoneCountDownNotification          @"BindPhoneCountDownNotification"

#define LoginCountDownSecondNotification        @"LoginCountDownSecondNotification"
#define BindPhoneCountDownSecondNotification    @"BindPhoneCountDownSecondNotification"

NS_ASSUME_NONNULL_BEGIN

#define CountDown    [CountDownManager sharedCountDownManager]

typedef NS_ENUM(NSInteger, kCountDownType) {
    CountDownTypeLogin = 0,
    CountDownTypeBindPhone,
};

@interface CountDownManager : NSObject

SINGLETON_H(CountDownManager)
- (void)timerCountDownWithType:(kCountDownType)countDownType;
- (void)cancelTimerWithType:(kCountDownType)countDownType;

@end

NS_ASSUME_NONNULL_END
