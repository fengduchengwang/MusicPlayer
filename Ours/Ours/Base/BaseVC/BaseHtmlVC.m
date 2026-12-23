//
//  BaseHtmlVC.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "BaseHtmlVC.h"
#import <WebKit/WebKit.h>

@interface BaseHtmlVC () <WKNavigationDelegate, WKUIDelegate>
@property (nonatomic, strong) WKWebView *webView;
@end

@implementation BaseHtmlVC

- (void)viewDidLoad {
    [super viewDidLoad];
}

- (void)loadView {
    [super loadView];
    
    NSString *deCodeStr = [self deCode:_xmlString];
    [self.webView loadHTMLString:[self fitSizeHTML:deCodeStr] baseURL:nil];
}

- (NSString *)deCode:(NSString *)base64String{
    if ([Tools isBlankString:base64String]) {
        return @"";
    }
    NSData *data = [[NSData alloc]initWithBase64EncodedString:base64String options:NSDataBase64DecodingIgnoreUnknownCharacters];
    NSString *string = [[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding];
    return string;
}

- (NSString *)fitSizeHTML:(NSString *)html {
    return [NSString stringWithFormat:@"<meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0'><meta name='apple-mobile-web-app-capable' content='yes'><meta name='apple-mobile-web-app-status-bar-style' content='black'><meta name='format-detection' content='telephone=no'><style type='text/css'>video{width:%@} img{width:%@ !important} img{height:auto !important} p{font-size:15px}</style>%@",@"100%",@"100%",html];
}

- (WKWebView *)webView {
    if (!_webView) {
        _webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, ScreenHeight - NavigationBarHeight)];
        _webView.UIDelegate = self;
        _webView.navigationDelegate = self;
        [self.contentView addSubview:_webView];
        self.contentView.scrollEnabled = NO;
    }
    return _webView;
}

- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    [self playVideo];
}

- (void)playVideo {
    NSString *script = @"var videos = document.querySelectorAll(\"video\"); for (var i = videos.length - 1; i >= 0; i--) { var ivideo = videos[i]; ivideo.setAttribute(\"webkit-playsinline\",\"\"); ivideo.play(); ivideo.pause();};";
    [_webView evaluateJavaScript:script completionHandler:nil];
}

@end
