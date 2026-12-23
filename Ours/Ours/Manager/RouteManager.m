//
//  RouteManager.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "RouteManager.h"
#import "LocationModel.h"

@implementation RouteManager
+ (void)routeWithModel:(RouteModel *)model {
    if ([model.clickEvent isEqualToString:@"HtmlLink"]) {
        NSString *title = model.options[@"htmlTitle"];
        if ([Tools isBlankString:title]) {
            [VC showViewControllerWithName:BaseWebPage param:@{@"url":NotNull(model.content),@"navigationBarHidden":@(YES)}];
        }else {
            [VC showViewControllerWithName:BaseWebPage param:@{@"url":NotNull(model.content),@"title":title}];
        }
    }else if ([model.clickEvent isEqualToString:@"NativeLink"]) {
        if (model.options[@"needLogin"]) {
            if (!App.user.isLogin) {
                [Login login:^(BOOL value) {
                }];
                return;
            }
        }
        SEL selector = NSSelectorFromString(StrFormat(@"%@:", model.content));
        if ([self respondsToSelector:selector]) {
            [self performSelector:selector withObject:model.options afterDelay:0];
        }
    }else if ([model.clickEvent isEqualToString:@"Toast"]) {
        [Tools showToast:NotNull(model.content)];
    }
}

+ (void)home:(NSDictionary *)options {
    [VC switchTabAtIndex:TabIndexHome];
}

@end
