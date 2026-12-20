//
//  RouteManager.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "RouteModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface RouteManager : NSObject
+ (void)routeWithModel:(RouteModel *)model;
@end

NS_ASSUME_NONNULL_END
