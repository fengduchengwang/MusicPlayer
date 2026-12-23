//
//  ResponseModel.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "ResponseModel.h"

@implementation ResponseModel

- (id)initModelWithDic:(NSDictionary *)dic path:(NSString *)path {
    self = [super init];
    if (self) {
        self.path = path;
        self.code = dic[@"code"];
        self.desc = dic[@"desc"];
        self.success = [self.code isEqualToString:@"1"];
        if ([Tools isBlankObject:dic[@"data"]]) {
            return self;
        }
        if ([dic[@"data"] isKindOfClass:[NSString class]]) {
            self.dataStr = NotNull(dic[@"data"]);
        }
        if ([dic[@"data"] isKindOfClass:[NSNumber class]]) {
            self.dataNumber = dic[@"data"];
        }
        if ([dic[@"data"] isKindOfClass:[NSArray class]]) {
            self.dataArr = dic[@"data"];
        }
        if ([dic[@"data"] isKindOfClass:[NSDictionary class]]) {
            self.dataDic = dic[@"data"];
        }
    }
    return self;
}

@end
