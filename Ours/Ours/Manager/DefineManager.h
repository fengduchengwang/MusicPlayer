//
//  DefineManager.h
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#ifndef DefineManager_h
#define DefineManager_h

#define WechatId @"wxedb64c4558171aa4"
#define AliPayId @"2021002177698776"

#define NotNull(str)                [Tools isBlankString:str]?@"":str
#define StrValue(value, dotNum)     [NSString stringWithFormat:[NSString stringWithFormat:@"%%.%df",dotNum],(double)value]
#define StrFormat(format, args...)  [NSString stringWithFormat:format, args]
#define ImageWithName(name)         [UIImage imageNamed:name]
#define URLEncode(urlstring)        [NSURL URLWithString:[Tools urlZhEncode:urlstring]]
#define FONT(value)                 [UIFont systemFontOfSize:value]
#define FONT_BOLD(value)            [UIFont boldSystemFontOfSize:value]

#define LeftMargin                  16.0
#define TopSpace                    12.0
#define SafeWidth                   (ScreenWidth - 2*LeftMargin)
#define ScreenWidth                 ([UIScreen mainScreen].bounds.size.width)
#define ScreenHeight                ([UIScreen mainScreen].bounds.size.height)
#define TopWindow                   ((AppDelegate *)UIApplication.sharedApplication.delegate).window
#define StatusBarHeight             MAX(TopWindow.safeAreaInsets.top, TopWindow.windowScene.statusBarManager.statusBarFrame.size.height)
#define NavigationBarHeight         (44.0 + StatusBarHeight)
#define SafeAreaBottomHeight        (TopWindow.safeAreaInsets.bottom)
#define TabBarHeight                (49.0 + SafeAreaBottomHeight)
#define WScale                      (ScreenWidth/375.0)            // 宽度比例 - 相对于375屏

#define kWeakself                   __weak typeof(self) weakSelf = self

#define IOS_VRESION_11              ([[[UIDevice currentDevice] systemVersion] floatValue] >= 11)
#define IOS_VRESION_12              ([[[UIDevice currentDevice] systemVersion] floatValue] >= 12)
#define IOS_VRESION_13              ([[[UIDevice currentDevice] systemVersion] floatValue] >= 13)
#define IOS_VRESION_14              ([[[UIDevice currentDevice] systemVersion] floatValue] >= 14)
#define IOS_VRESION_15              ([[[UIDevice currentDevice] systemVersion] floatValue] >= 15)
#define IOS_VRESION_16              ([[[UIDevice currentDevice] systemVersion] floatValue] >= 16)


#define COLORA(r,g,b,a)             [UIColor colorWithRed:(float)r/255.0 green:(float)g/255.0 blue:(float)b/255.0 alpha:a]
#define COLOR(r,g,b)                [UIColor colorWithRed:(float)r/255.0 green:(float)g/255.0 blue:(float)b/255.0 alpha:1.0]
#define ClearColor                  [UIColor clearColor]
#define MainColor                   COLOR(0, 153, 255)
#define BGColor                     COLOR(249, 249, 249)
#define ShadowGrayColor             COLOR(224,224,224)
#define LineGrayColor               COLOR(241,241,241)
#define TextBlackColor              COLOR(33,33,33)
#define TextGrayColor               COLOR(117,117,117)
#define TextLightGrayColor          COLOR(189,189,189)

#ifndef Dispatch_main_async_safe
#define Dispatch_main_async_safe(block)\
    if (dispatch_queue_get_label(DISPATCH_CURRENT_QUEUE_LABEL) == dispatch_queue_get_label(dispatch_get_main_queue())) {\
        block();\
    } else {\
        dispatch_async(dispatch_get_main_queue(), block);\
    }
#endif

#define HideSelectorLeakWarning(Stuff) \
do { \
    _Pragma("clang diagnostic push") \
    _Pragma("clang diagnostic ignored \"-Warc-performSelector-leaks\"") \
    Stuff; \
    _Pragma("clang diagnostic pop") \
} while (0)

// 单例.h文件
#define SINGLETON_H(name)           + (instancetype)shared##name;

// 单例.m文件
#define SINGLETON_M(name) \
static id _instance; \
\
+ (instancetype)allocWithZone:(struct _NSZone *)zone \
{ \
static dispatch_once_t onceToken; \
dispatch_once(&onceToken, ^{ \
_instance = [super allocWithZone:zone]; \
}); \
return _instance; \
} \
\
+ (instancetype)shared##name \
{ \
static dispatch_once_t onceToken; \
dispatch_once(&onceToken, ^{ \
_instance = [[self alloc] init]; \
}); \
return _instance; \
} \
\
- (id)copyWithZone:(NSZone *)zone \
{ \
return _instance; \
}

#ifdef DEBUG

#define DLog( s, ... ) printf("class: <%p %s:(%d) > method: %s \n%s\n", self, [[[NSString stringWithUTF8String:__FILE__] lastPathComponent] UTF8String], __LINE__, __PRETTY_FUNCTION__, [[NSString stringWithFormat:(s), ##__VA_ARGS__] UTF8String] )
#endif

#endif
