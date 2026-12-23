//
//  BaseHtmlView.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "BaseHtmlView.h"
#import <WebKit/WebKit.h>

@interface BaseHtmlView () <WKNavigationDelegate, WKUIDelegate>
@property (nonatomic, strong) WKWebView *webView;
@end

@implementation BaseHtmlView

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
    }
    return self;
}

- (void)setContent:(NSString *)content {
    _content = content;
    NSString *deCodeStr = [self deCode:_content];
    [self.webView loadHTMLString:[self fitSizeHTML:deCodeStr] baseURL:nil];
}

- (NSString *)deCode:(NSString *)base64String{
    if ([Tools isBlankString:base64String]) {
        return @"";
    }
    NSData *data = [[NSData alloc]initWithBase64EncodedString:base64String options:NSDataBase64DecodingIgnoreUnknownCharacters];
    NSString *string = [[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding];
    if ([Tools isBlankString:string]) {
        string = [[NSString alloc] initWithData:[self transferUTF8Data:data] encoding:NSUTF8StringEncoding];
    }
    return string;
}

- (NSData *)transferUTF8Data:(NSData *)data {
    NSMutableData *resData = [[NSMutableData alloc] initWithCapacity:data.length];
    NSData *replacement = [@"❔" dataUsingEncoding:NSUTF8StringEncoding];
    uint64_t index = 0;
    const uint8_t *bytes = data.bytes;
    long dataLength = (long) data.length;
    while (index < dataLength) {
        uint8_t len = 0;
        uint8_t firstChar = bytes[index];
        if ((firstChar & 0x80) == 0 && (firstChar == 0x09 || firstChar == 0x0A || firstChar == 0x0D || (0x20 <= firstChar && firstChar <= 0x7E))) {
            len = 1;
        }else if ((firstChar & 0xE0) == 0xC0 && (0xC2 <= firstChar && firstChar <= 0xDF)) {
            if (index + 1 < dataLength) {
                uint8_t secondChar = bytes[index + 1];
                if (0x80 <= secondChar && secondChar <= 0xBF) {
                    len = 2;
                }
            }
        }else if ((firstChar & 0xF0) == 0xE0) {
            if (index + 2 < dataLength) {
                uint8_t secondChar = bytes[index + 1];
                uint8_t thirdChar = bytes[index + 2];
                
                if (firstChar == 0xE0 && (0xA0 <= secondChar && secondChar <= 0xBF) && (0x80 <= thirdChar && thirdChar <= 0xBF)) {
                    len = 3;
                }else if (((0xE1 <= firstChar && firstChar <= 0xEC) || firstChar == 0xEE || firstChar == 0xEF) && (0x80 <= secondChar && secondChar <= 0xBF) && (0x80 <= thirdChar && thirdChar <= 0xBF)) {
                    len = 3;
                }else if (firstChar == 0xED && (0x80 <= secondChar && secondChar <= 0x9F) && (0x80 <= thirdChar && thirdChar <= 0xBF)) {
                    len = 3;
                }
            }
        }else if ((firstChar & 0xF8) == 0xF0) {
            if (index + 3 < dataLength) {
                uint8_t secondChar = bytes[index + 1];
                uint8_t thirdChar = bytes[index + 2];
                uint8_t fourthChar = bytes[index + 3];
                
                if (firstChar == 0xF0) {
                    if ((0x90 <= secondChar & secondChar <= 0xBF) && (0x80 <= thirdChar && thirdChar <= 0xBF) && (0x80 <= fourthChar && fourthChar <= 0xBF)) {
                        len = 4;
                    }
                }else if ((0xF1 <= firstChar && firstChar <= 0xF3)) {
                    if ((0x80 <= secondChar && secondChar <= 0xBF) && (0x80 <= thirdChar && thirdChar <= 0xBF) && (0x80 <= fourthChar && fourthChar <= 0xBF)) {
                        len = 4;
                    }
                }else if (firstChar == 0xF3) {
                    if ((0x80 <= secondChar && secondChar <= 0x8F) && (0x80 <= thirdChar && thirdChar <= 0xBF) && (0x80 <= fourthChar && fourthChar <= 0xBF)) {
                        len = 4;
                    }
                }
            }
        }else if ((firstChar & 0xFC) == 0xF8) {
            len = 0;
        }else if ((firstChar & 0xFE) == 0xFC) {
            len = 0;
        }

        if (len == 0) {
            index++;
            [resData appendData:replacement];
        }else {
            [resData appendBytes:bytes + index length:len];
            index += len;
        }
    }
    return resData;
}

- (NSString *)fitSizeHTML:(NSString *)html {
    return [NSString stringWithFormat:@"<meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0'><meta name='apple-mobile-web-app-capable' content='yes'><meta name='apple-mobile-web-app-status-bar-style' content='black'><meta name='format-detection' content='telephone=no'><style type='text/css'>video{width:%@} img{width:%@ !important} img{height:auto !important} p{font-size:15px}</style>%@",@"100%",@"100%",html];
}

- (WKWebView *)webView {
    if (!_webView) {
        _webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, self.width, self.height)];
        _webView.scrollView.scrollEnabled = NO;
        _webView.UIDelegate = self;
        _webView.navigationDelegate = self;
        [self addSubview:_webView];
    }
    return _webView;
}

- (void)webView:(nonnull WKWebView *)webView decidePolicyForNavigationAction:(nonnull WKNavigationAction *)navigationAction decisionHandler:(nonnull void (^)(WKNavigationActionPolicy))decisionHandler {
    NSString *absoluteString = navigationAction.request.URL.absoluteString;
    if ([navigationAction.request.URL.absoluteString containsString:@"https"]) {
        decisionHandler(WKNavigationActionPolicyCancel);
        NSString *contentStr = [absoluteString substringFromIndex:8];
        contentStr = [contentStr substringToIndex:contentStr.length - 1];
        if (self.hyperlinkTapBlock) {
            self.hyperlinkTapBlock(contentStr);
        }
    }else {
        decisionHandler(WKNavigationActionPolicyAllow);
    }
}

- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    [webView evaluateJavaScript:@"document.body.scrollHeight;"completionHandler:^(NSNumber *result, NSError * _Nullable error){
        CGFloat height = result.doubleValue;
        self.height = height;
        webView.height = height;
        if (self.loadFinishBlock) {
            self.loadFinishBlock();
        }
    }];
}

@end
