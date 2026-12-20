//
//  JSManager.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>

NS_ASSUME_NONNULL_BEGIN

#define JS    [JSManager sharedJSManager]

@interface JSManager : NSObject

@property (nonatomic, strong) WKWebView *respondsWebView;
@property (nonatomic, copy) NSString *key;
@property (nonatomic, copy) NSString *callbackId;

SINGLETON_H(JSManager)

- (void)receiveScriptMessage:(WKScriptMessage *)message;

@end

NS_ASSUME_NONNULL_END

