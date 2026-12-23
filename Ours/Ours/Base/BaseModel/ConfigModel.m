//
//  ConfigModel.m
//  Ours
//
//  Created by hao on 2023/1/6.
//

#import "ConfigModel.h"

@implementation ConfigModel

- (void)configData:(NSDictionary *)dic {
    self.openScreenImage = [UIImageView new];
    self.openScreenImageUrl = dic[@"OPEN_SCREEN"];
    self.openScreenJumpUrl = dic[@"OPEN_SCREEN_LINK"];
}

@end
