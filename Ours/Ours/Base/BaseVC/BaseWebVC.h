//
//  BaseWebVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "BaseViewController.h"
#import <WebKit/WebKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BaseWebVC : BaseViewController

@property (nonatomic, strong) WKWebView *webView;
@property (nonatomic, copy) NSString *url;
@property (nonatomic, assign) BOOL canRefresh;
@property (nonatomic, assign) BOOL isPresent;

- (void)loadRequest;
@end

NS_ASSUME_NONNULL_END
