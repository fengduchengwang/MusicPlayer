//
//  LoginManager.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#define Login   [LoginManager sharedLoginManager]

@interface LoginManager : NSObject

SINGLETON_H(LoginManager)
- (void)login:(ReturnBoolBlock)block;

@end

NS_ASSUME_NONNULL_END
