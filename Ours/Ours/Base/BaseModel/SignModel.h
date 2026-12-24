//
//  SignModel.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SignModel : NSObject <NSSecureCoding>

//token
@property (nonatomic, copy) NSString *token;

//apppId
@property (nonatomic, copy) NSString *appId;

@end

NS_ASSUME_NONNULL_END
