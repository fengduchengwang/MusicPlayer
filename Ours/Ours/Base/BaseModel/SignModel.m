//
//  SignModel.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "SignModel.h"

@implementation SignModel

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        self.token = [coder decodeObjectForKey:@"token"];
        self.appId = [coder decodeObjectForKey:@"appId"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.token forKey:@"token"];
    [coder encodeObject:self.appId forKey:@"appId"];
}


@end
