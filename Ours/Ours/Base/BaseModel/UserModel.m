//
//  UserModel.m
//  Ours
//
//  Created by hao on 2023/1/6.
//

#import "UserModel.h"

@implementation UserModel

- (id)init{
    self = [super init];
    if (self) {
    }
    return self;
}

- (void)loginUserData:(NSDictionary *)dic {
    self.isLogin = YES;
    [self resetUserInfo:dic[@"loginDto"]];
}

- (void)resetUserInfo:(NSDictionary *)dic {
    self.userName = dic[@"userName"];
    self.userId = [dic[@"userId"] integerValue];
    self.phone = dic[@"phone"];
    self.vip = [dic[@"vip"] boolValue];
    self.userState = [dic[@"userState"] integerValue];
    self.existPassword = [dic[@"existPassword"] boolValue];
    self.nickname = dic[@"nickName"];
    self.dateOfBirth = dic[@"dateOfBirth"];
    self.email = dic[@"email"];
    NSString *sex = dic[@"sex"];
    if ([sex isEqualToString:@"0"]) {
        self.sex = @"女";
    }else if ([sex isEqualToString:@"1"]) {
        self.sex = @"男";
    }else {
        self.sex = @"";
    }
    self.headUrl = dic[@"headUrl"];
    self.point = dic[@"userMembershipInfo"][@"point"];
    self.memberDic = dic[@"userMembershipInfo"];
    self.isShowPower = [dic[@"isShowPower"] boolValue];
    self.isOldMember = [dic[@"isOldMember"] boolValue];
    self.isOldPeople = [dic[@"oldSign"] boolValue];
}

- (void)clearUserInfo {
    self.isLogin = NO;
    self.userName = @"";
    self.nickname = @"";
    self.existPassword = NO;
    self.phone = @"";
    self.userId = 0;
    self.userState = 0;
    self.vip = NO;
    self.dateOfBirth = @"";
    self.email = @"";
    self.sex = @"";
    self.headUrl = @"";
    self.point = @"";
    self.memberDic = @{};
    self.isShowPower = NO;
    self.isOldMember = NO;
    self.isOldPeople = NO;
}

@end
