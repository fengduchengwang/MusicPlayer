//
//  RouteModel.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface RouteModel : NSObject

@property (nonatomic, copy) NSString *clickEvent;//[ HtmlLink, NativeLink, Toast ]
@property (nonatomic, copy) NSString *content;//[页面地址，native页面ID，toast弹框内容];
@property (nonatomic, copy) NSDictionary *options;//参数
@property (nonatomic, copy) NSString *url;
@property (nonatomic, copy) NSString *marks;
@property (nonatomic, strong) NSString *iconName;
@property (nonatomic, strong) NSString *pictureName;
@property (nonatomic, strong) NSString *desc;
@property (nonatomic, assign) BOOL enable;
@property (nonatomic, assign) BOOL needLogin;

@end

NS_ASSUME_NONNULL_END
