//
//  LoginManager.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "LoginManager.h"
#import "LoginVC.h"

@interface LoginManager()
@property (nonatomic, copy) ReturnBoolBlock resultBlock;
@end

@implementation LoginManager

SINGLETON_M(LoginManager)

- (void)login:(ReturnBoolBlock)block {
    self.resultBlock = block;
    LoginVC *login = [[LoginVC alloc] init];
    login.navigationBarHidden = YES;
    login.modalPresentationStyle = UIModalPresentationFullScreen;
    kWeakself;
    login.loginBLock = ^(BOOL value) {
        if (weakSelf.resultBlock) {
            weakSelf.resultBlock(value);
        }
        if (value) {
            [self requestUserInfo];
        }
    };
    [VC presentViewController:login animated:YES completion:nil];
}

- (void)requestUserInfo {
    [Network postWithPath:R_userInfo params:@{} success:^(ResponseModel *responseDataModel) {
        if (responseDataModel.success) {
            [App.user resetUserInfo:responseDataModel.dataDic];
        }
    } failure:^(NSError *error) {
    }];
}

@end
