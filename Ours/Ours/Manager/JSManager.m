//
//  JSManager.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "JSManager.h"
#import "SignModel.h"
#import "LoginManager.h"
#import "RouteModel.h"
#import "PhotoManager.h"

@interface JSManager ()
@property (nonatomic, copy) ReturnDicBlock payCancelBlock;
@property (nonatomic, copy) ReturnDicBlock paySuccessBlock;
@property (nonatomic, copy) ReturnDicBlock payTimeoutBlock;
@end

@implementation JSManager

SINGLETON_M(JSManager)

- (void)receiveScriptMessage:(WKScriptMessage *)message {
    NSDictionary *dic = message.body;
    if ([Tools isBlankObject:dic]) {
        return;
    }
    self.key = dic[@"data"];
    if ([Tools isBlankString:self.key]) {
        return;
    }
    self.callbackId = [dic[@"callbackId"] stringValue];
    
    SEL selector = NSSelectorFromString(StrFormat(@"%@:", self.key));
    if ([self respondsToSelector:selector]) {
//        HideSelectorLeakWarning(jsResult = [self performSelector:selector withObject:dic]);
        [self performSelector:selector withObject:dic afterDelay:0];
    }else {
        [self callBack:@""];
    }
}

- (void)callBack:(NSString *)str {
    if ([Tools isBlankString:str]) {
        str = @"";
    }
    NSString *js = [NSString stringWithFormat:@"window.JSBridge.receiveMessage({data:'%@',callbackId:%@});", NotNull(str), NotNull(self.callbackId)];
    [self.respondsWebView evaluateJavaScript:js completionHandler:^(id object, NSError * _Nullable error) {
        NSLog(@"obj:%@---error:%@", object, error);
    }];
}

- (void)jsGetUserToken:(NSDictionary *)dic {
    SignModel *sign;
    if (App.user.isLogin) {
        sign = [CacheManager objectForKey:@"sign"];
    }
    [self callBack:sign.token];
}

- (void)jsGetUserId:(NSDictionary *)dic {
    if (App.user.isLogin) {
        [self callBack:StrFormat(@"%@", @(App.user.userId))];
    }else {
        [self callBack:@""];
    }
}

@end
