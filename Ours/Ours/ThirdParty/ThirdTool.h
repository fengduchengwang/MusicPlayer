//
//  ThirdTool.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>

#if __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_10_0
#import <UserNotifications/UserNotifications.h>
#endif

#import "IQKeyboardManager.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, LoginType) {
    LoginTypeQQ = 0,
    LoginTypeWechat,
    LoginTypeSina,
    LoginTypeAlipay,
    LoginTypeOther,
};

typedef NS_ENUM(NSInteger, ShareType) {
    ShareTypeQQ = 0,
    ShareTypeWechat,
    ShareTypeSina,
    ShareTypeAlipay,
    ShareTypeOther,
};

typedef void(^ShareSuccessBlock)(void);
typedef void(^ShareFailedBlock)(id parama);
typedef void(^LoginSuccessBlock)(id parama);
typedef void(^LoginFailedBlock)(void);
@interface ThirdTool : NSObject

+ (void)shareRegister;


@end

NS_ASSUME_NONNULL_END
