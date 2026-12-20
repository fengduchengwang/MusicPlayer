//
//  Tools.m
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "Tools.h"
#import "MBProgressHUD.h"
#import <AVFoundation/AVFoundation.h>

static const CGFloat kSaveMediaImageMaxPixel = 1920.0;
static const NSInteger kSaveMediaImageMaxKB = 800;

@implementation Tools

+ (UIColor*) getUIColorWithHex:(int)rgbValue {
    return [UIColor colorWithRed:((float)((rgbValue & 0xFF0000) >> 16))/255.0 green:((float)((rgbValue & 0xFF00) >> 8))/255.0 blue:((float)(rgbValue & 0xFF))/255.0 alpha:1.0];
}

+ (UIImage *)imageWithColor:(UIColor *)color {
    return [self imageWithColor:color size:CGSizeMake(10, 10)];
}

+ (UIImage *)imageWithColor:(UIColor *)color size:(CGSize)size {
    UIGraphicsBeginImageContextWithOptions(size, NO, 0);
    [color setFill];
    
    CGRect rect = CGRectMake(0, 0, size.width, size.height);
    UIRectFill(rect);
    
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    
    return image;
}

+ (BOOL)isBlankObject:(NSObject *)object {
    if (object == nil || [object isEqual:[NSNull null]]) {
        return YES;
    }
    return NO;
}

+ (BOOL)isBlankString:(NSString *)string {
    if (string == nil || string == NULL) {
        return YES;
    }
    if ([string isKindOfClass:[NSNull class]]) {
        return YES;
    }
    if ([string caseInsensitiveCompare:@"null"] == NSOrderedSame) {
        return YES;
    }
    if (string.length == 0) {
        return YES;
    }
    return NO;
}

+ (NSString *)cutLeftRightBlankSpacing:(NSString *)content {
    NSString *newContent = [content stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    return newContent;
}

+ (BOOL)isValidPhoneNo:(NSString *)phoneNo {
    NSString *emailRegex = @"^((13[0-9])|(14[0-9])|(15[0-9])|(16[0-9])|(17[0-9])|(18[0-9])|(19[0-9]))\\d{8}$";
    NSPredicate *emailTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", emailRegex];
    return [emailTest evaluateWithObject:phoneNo];
}

+ (BOOL)isValidEmail:(NSString *)email {
    NSString *emailRegex = @"^([a-zA-Z0-9_\\-\\.]+)@((\\[[0-9]{1,3}\\.[0-9]{1,3}\\.[0-9]{1,3}\\.)|(([a-zA-Z0-9\\-]+\\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})(\\]?)$";
    NSPredicate *emailTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", emailRegex];
    return [emailTest evaluateWithObject:email];
}

+ (NSString*)phoneNoPrivacy:(NSString *)phoneNo {
    if ([self isBlankString:phoneNo] || ![self isValidPhoneNo:phoneNo]) {
        return @"";
    }else{
        return StrFormat(@"%@****%@", [phoneNo substringToIndex:3], [phoneNo substringFromIndex:7]);
    }
}

+ (BOOL)stringContainsEmoji:(NSString *)string {
    __block BOOL returnValue = NO;
    
    [string enumerateSubstringsInRange:NSMakeRange(0, [string length])
                               options:NSStringEnumerationByComposedCharacterSequences
                            usingBlock:^(NSString *substring, NSRange substringRange, NSRange enclosingRange, BOOL *stop) {
                                const unichar hs = [substring characterAtIndex:0];
                                if (0xd800 <= hs && hs <= 0xdbff) {
                                    if (substring.length > 1) {
                                        const unichar ls = [substring characterAtIndex:1];
                                        const int uc = ((hs - 0xd800) * 0x400) + (ls - 0xdc00) + 0x10000;
                                        if (0x1d000 <= uc && uc <= 0x1f77f) {
                                            returnValue = YES;
                                        }
                                    }
                                } else if (substring.length > 1) {
                                    const unichar ls = [substring characterAtIndex:1];
                                    if (ls == 0x20e3) {
                                        returnValue = YES;
                                    }
                                } else {
                                    if (0x2100 <= hs && hs <= 0x27ff) {
                                        returnValue = YES;
                                    } else if (0x2B05 <= hs && hs <= 0x2b07) {
                                        returnValue = YES;
                                    } else if (0x2934 <= hs && hs <= 0x2935) {
                                        returnValue = YES;
                                    } else if (0x3297 <= hs && hs <= 0x3299) {
                                        returnValue = YES;
                                    } else if (hs == 0xa9 || hs == 0xae || hs == 0x303d || hs == 0x3030 || hs == 0x2b55 || hs == 0x2b1c || hs == 0x2b1b || hs == 0x2b50) {
                                        returnValue = YES;
                                    }
                                }
                            }];
    
    return returnValue;
}

+ (int)getRandomNumber:(int)startValue to:(int)endValue {
    int intVal = (int)(startValue + (arc4random() % (endValue - startValue + 1)));
    return intVal;
}

+ (CGSize)getSizeByString:(NSString*)str fontValue:(CGFloat)fontValue maxSize:(CGSize)size {
    NSDictionary *attrs = @{NSFontAttributeName : FONT(fontValue)};
    CGSize sizeaa = [str boundingRectWithSize:size options:NSStringDrawingUsesLineFragmentOrigin attributes:attrs context:nil].size;
    return sizeaa;
}

+ (CGSize)getMediumSizeByString:(NSString*)str fontValue:(CGFloat)fontValue maxSize:(CGSize)size {
    NSDictionary *attrs = @{NSFontAttributeName : FONT_BOLD(fontValue)};
    CGSize sizeaa = [str boundingRectWithSize:size options:NSStringDrawingUsesLineFragmentOrigin attributes:attrs context:nil].size;
    return sizeaa;
}

+ (void)showToast:(NSString *)str {
    [Tools showToast:str time:1.5];
}

+ (void)showToast:(NSString *)str time:(NSTimeInterval)time {
    if (str.length == 0) {
        return;
    }
    UIImageView *bgView = [[UIImageView alloc] initWithFrame:TopWindow.bounds];
    bgView.userInteractionEnabled = YES;
    
    float viewWith = ScreenWidth / 2;
    UILabel* label = [[UILabel alloc] initWithFrame:CGRectMake(10.f, 10.f, viewWith - 20, 0)];
    [label setText:str];
    [label setNumberOfLines:0];
    [label setFont:FONT(15)];
    [label setTextAlignment:NSTextAlignmentCenter];
    [label setBackgroundColor:[UIColor clearColor]];
    [label setTextColor:[UIColor whiteColor]];
    [label sizeToFit];

    UIView *grayView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, label.width + 20, label.height + 20)];
    grayView.layer.cornerRadius = 10;
    grayView.backgroundColor = COLORA(0.2f, 0.2f, 0.2f, 0.6f);
    [grayView addSubview:label];
    [bgView addSubview:grayView];
    grayView.center = bgView.center;
    
    [TopWindow addSubview:bgView];
    
    [UIView animateWithDuration:0.2f
                     animations:^{
                         grayView.alpha = 1;
                     }
                     completion:^(BOOL finished){
                         [NSTimer scheduledTimerWithTimeInterval:time-0.4f
                                                          target:self
                                                        selector:@selector(hideTip:)
                                                        userInfo:bgView
                                                         repeats:NO];
                     }];
}

+ (void)hideTip:(NSTimer *)timer {
    UIView* flashTipView = (UIView *)[timer userInfo];
    [UIView animateWithDuration:0.2f
                     animations:^{
                         flashTipView.alpha = 0;
                     }
                     completion:^(BOOL finished){
                         [flashTipView removeFromSuperview];
                     }];
}

+ (void)showAlertTitle:(NSString *)title content:(NSString *)content btnText:(NSString *)btnText {
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:title message:content preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:btnText style:UIAlertActionStyleCancel handler:nil];
    [cancelAction setValue:MainColor forKey:@"_titleTextColor"];
    [alertVC addAction:cancelAction];
    [VC presentViewController:alertVC animated:YES completion:nil];
}

+ (NSDictionary *)dictionaryWithJsonString:(NSString *)jsonString {
    if (jsonString == nil) {
        return nil;
    }
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData
                                                        options:NSJSONReadingMutableContainers
                                                          error:&err];
    if(err){
        NSLog(@"json解析失败：%@",err);
        return nil;
    }
    return dic;
}

// 字典转json字符串方法

 + (NSString *)jsonStringWithDictionary:(NSDictionary *)dic {
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:&error];
    NSString *jsonString;
    if (!jsonData) {
        NSLog(@"%@",error);
    }else{
        jsonString = [[NSString alloc]initWithData:jsonData encoding:NSUTF8StringEncoding];
    }
    NSMutableString *mutStr = [NSMutableString stringWithString:jsonString];
    NSRange range = {0,jsonString.length};
    //去掉字符串中的空格
    [mutStr replaceOccurrencesOfString:@" " withString:@"" options:NSLiteralSearch range:range];
    NSRange range2 = {0,mutStr.length};
    //去掉字符串中的换行符
    [mutStr replaceOccurrencesOfString:@"\n" withString:@"" options:NSLiteralSearch range:range2];
    return mutStr;
}

+ (NSArray *)arrayWithJsonString:(NSString *)jsonString {
    if (jsonString == nil) {
        return nil;
    }
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err = nil;
    NSArray *arr = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&err];
    if(err){
        NSLog(@"arr解析失败：%@",err);
        return nil;
    }
    return arr;
}

+ (NSString *)urlZhEncode:(NSString *)urlStr {
    if ([Tools isBlankString:urlStr]) {
        return @"";
    }
    NSString *encodedString = [urlStr stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    return encodedString;
}

+ (void)callWithPhoneNo:(NSString *)str {
    if ([Tools isBlankString:str]) {
        return;
    }
    NSString *temp = [str stringByReplacingOccurrencesOfString:@" " withString:@""];
    temp = [temp stringByReplacingOccurrencesOfString:@"\r" withString:@""];
    temp = [temp stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    if (temp.length == 0) {
        return;
    }
    NSMutableString *callStr=[[NSMutableString alloc] initWithFormat:@"telprompt://%@",temp];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:callStr] options:@{} completionHandler:nil];
}

+ (UIImage *)scaleSizeImage:(UIImage *)image toSize:(CGSize)size{
    if (image.size.width > size.width) {
        UIGraphicsBeginImageContext(size);
        [image drawInRect:CGRectMake(0, 0, size.width, size.height)];
        UIImage * resultImage = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        return resultImage;
    }
    return image;
}

+ (UIImage *)scaleBiteImage:(UIImage *)image toKBite:(NSInteger)kbite {
    if (!image) {
        return image;
    }
    kbite*=1024;
    CGFloat scale = 0.9f;
    CGFloat maxScale = 0.1f;
    NSData *imageData = UIImageJPEGRepresentation(image, scale);
    while ([imageData length] > kbite && scale > maxScale) {
        scale -= 0.1;
        imageData = UIImageJPEGRepresentation(image, scale);
    }
    return [UIImage imageWithData:imageData];
}

+ (UIImage *)scaledImageForStorage:(UIImage *)image maxPixel:(CGFloat)maxPixel {
    if (!image) {
        return nil;
    }
    CGFloat pixelW = image.size.width * image.scale;
    CGFloat pixelH = image.size.height * image.scale;
    if (pixelW <= maxPixel && pixelH <= maxPixel) {
        return image;
    }
    CGFloat ratio = MIN(maxPixel / pixelW, maxPixel / pixelH);
    CGSize newSize = CGSizeMake(floor(image.size.width * ratio), floor(image.size.height * ratio));
    UIGraphicsBeginImageContextWithOptions(newSize, YES, 1.0);
    [image drawInRect:CGRectMake(0, 0, newSize.width, newSize.height)];
    UIImage *result = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return result ?: image;
}

+ (BOOL)ensureParentDirectoryForFile:(NSString *)filePath {
    NSString *dir = [filePath stringByDeletingLastPathComponent];
    if (dir.length == 0) {
        return NO;
    }
    NSError *error = nil;
    if (![[NSFileManager defaultManager] fileExistsAtPath:dir]) {
        return [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:&error];
    }
    return YES;
}

+ (BOOL)saveCompressedImageFromPath:(NSString *)sourcePath toPath:(NSString *)destPath {
    if (sourcePath.length == 0 || destPath.length == 0) {
        return NO;
    }
    UIImage *image = [UIImage imageWithContentsOfFile:sourcePath];
    if (!image) {
        return NO;
    }
    image = [self scaledImageForStorage:image maxPixel:kSaveMediaImageMaxPixel];
    image = [self scaleBiteImage:image toKBite:kSaveMediaImageMaxKB];
    NSData *data = UIImageJPEGRepresentation(image, 0.85);
    if (!data.length) {
        return NO;
    }
    if (![self ensureParentDirectoryForFile:destPath]) {
        return NO;
    }
    [[NSFileManager defaultManager] removeItemAtPath:destPath error:nil];
    return [data writeToFile:destPath atomically:YES];
}

+ (void)saveCompressedVideoFromPath:(NSString *)sourcePath toPath:(NSString *)destPath completion:(ReturnBoolBlock)completion {
    if (sourcePath.length == 0 || destPath.length == 0) {
        if (completion) {
            completion(NO);
        }
        return;
    }
    if (![self ensureParentDirectoryForFile:destPath]) {
        if (completion) {
            completion(NO);
        }
        return;
    }
    NSURL *sourceURL = [NSURL fileURLWithPath:sourcePath];
    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:sourceURL options:nil];
    AVAssetExportSession *session = [AVAssetExportSession exportSessionWithAsset:asset presetName:AVAssetExportPresetMediumQuality];
    if (!session) {
        NSError *copyError = nil;
        [[NSFileManager defaultManager] removeItemAtPath:destPath error:nil];
        BOOL copied = [[NSFileManager defaultManager] copyItemAtPath:sourcePath toPath:destPath error:&copyError];
        if (completion) {
            completion(copied);
        }
        return;
    }
    [[NSFileManager defaultManager] removeItemAtPath:destPath error:nil];
    session.outputURL = [NSURL fileURLWithPath:destPath];
    session.outputFileType = AVFileTypeMPEG4;
    session.shouldOptimizeForNetworkUse = YES;
    [session exportAsynchronouslyWithCompletionHandler:^{
        BOOL success = (session.status == AVAssetExportSessionStatusCompleted);
        if (!success) {
            [[NSFileManager defaultManager] removeItemAtPath:destPath error:nil];
            NSError *copyError = nil;
            success = [[NSFileManager defaultManager] copyItemAtPath:sourcePath toPath:destPath error:&copyError];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) {
                completion(success);
            }
        });
    }];
}

+ (void)saveCompressedAudioFromPath:(NSString *)sourcePath toPath:(NSString *)destPath completion:(ReturnBoolBlock)completion {
    if (sourcePath.length == 0 || destPath.length == 0) {
        if (completion) {
            completion(NO);
        }
        return;
    }
    if (![self ensureParentDirectoryForFile:destPath]) {
        if (completion) {
            completion(NO);
        }
        return;
    }
    NSURL *sourceURL = [NSURL fileURLWithPath:sourcePath];
    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:sourceURL options:nil];
    AVAssetExportSession *session = [AVAssetExportSession exportSessionWithAsset:asset presetName:AVAssetExportPresetAppleM4A];
    if (!session) {
        NSError *copyError = nil;
        [[NSFileManager defaultManager] removeItemAtPath:destPath error:nil];
        BOOL copied = [[NSFileManager defaultManager] copyItemAtPath:sourcePath toPath:destPath error:&copyError];
        if (completion) {
            completion(copied);
        }
        return;
    }
    [[NSFileManager defaultManager] removeItemAtPath:destPath error:nil];
    session.outputURL = [NSURL fileURLWithPath:destPath];
    session.outputFileType = AVFileTypeAppleM4A;
    session.shouldOptimizeForNetworkUse = YES;
    [session exportAsynchronouslyWithCompletionHandler:^{
        BOOL success = (session.status == AVAssetExportSessionStatusCompleted);
        if (!success) {
            [[NSFileManager defaultManager] removeItemAtPath:destPath error:nil];
            NSError *copyError = nil;
            success = [[NSFileManager defaultManager] copyItemAtPath:sourcePath toPath:destPath error:&copyError];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) {
                completion(success);
            }
        });
    }];
}

+ (void)addAttentionAnimation:(UIView *)view {
    //大小缩放
    CAKeyframeAnimation *scale = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale"];
    scale.values = @[@(0.1),@(2),@(0.7),@(1.3),@(1.0)];
//        scale.duration = 0.5;
    scale.calculationMode = kCAAnimationLinear;
    //透明度
    CAKeyframeAnimation *opacity = [CAKeyframeAnimation animationWithKeyPath:@"opacity"];
    opacity.values = @[@(1),@(0.3),@(1),@(0.8),@(1.0)];
    opacity.calculationMode = kCAAnimationLinear;
    
    CAAnimationGroup *animationGroup = [CAAnimationGroup animation];
    animationGroup.animations = @[scale, opacity];
    animationGroup.duration = 0.5;
    [view.layer addAnimation:animationGroup forKey:nil];
    [self shake];
}

+ (void)shake {
    if (@available(iOS 10.0, *)) {
        UIImpactFeedbackGenerator *impactLight = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
        [impactLight impactOccurred];
    }
}

+ (UIImage *)resetImageName:(NSString *)name color:(UIColor *)color {
    UIImage *image = ImageWithName(name);
    UIGraphicsBeginImageContextWithOptions(image.size, NO, 0.0f);
    [color setFill];
    CGRect bounds = CGRectMake(0, 0, image.size.width, image.size.height);
    UIRectFill(bounds);
    [image drawInRect:bounds blendMode:kCGBlendModeOverlay alpha:1.0f];
    [image drawInRect:bounds blendMode:kCGBlendModeDestinationIn alpha:1.0f];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (NSString *)base64String:(NSString *)str {
    if (!str) {
        return @"";
    }
    NSData *data = [str dataUsingEncoding:NSUTF8StringEncoding];
    NSString *base64Str = [data base64EncodedStringWithOptions:NSDataBase64EncodingEndLineWithLineFeed];
    if (!base64Str) {
        base64Str = @"";
    }
    return base64Str;
}

+ (NSString *)stringWithNumber:(NSNumber *)number {
    NSString *value = StrFormat(@"%lf", number.doubleValue);
    NSDecimalNumber *decNum = [[NSDecimalNumber alloc] initWithString:value];
    NSString *string = decNum.stringValue;
    return string;
}

+ (void)showHud {
    [self showHud:@""];
}

+ (void)showHud:(NSString *)tipsString {
    if ([UIApplication sharedApplication].keyWindow) {
        MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:[UIApplication sharedApplication].keyWindow animated:YES];
        if (tipsString.length > 0) {
            UILabel *tips = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 30)];
            tips.text = tipsString;
            tips.textColor = TextBlackColor;
            tips.font = FONT(12);
            tips.textAlignment = NSTextAlignmentCenter;
            tips.centerY = hud.height/2 + 50;
            [hud addSubview:tips];
        }
    }
    
//    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:[UIApplication sharedApplication].keyWindow animated:YES];
//    NSURL *fileUrl = [[NSBundle bundleWithPath:[[NSBundle mainBundle] bundlePath]]URLForResource:@"fun_escape_loading" withExtension:@"gif"];
//    CGImageSourceRef gifSource = CGImageSourceCreateWithURL((CFURLRef)fileUrl, NULL);//将GIF图片转换成对应的图片源
//    size_t frameCout = CGImageSourceGetCount(gifSource);//获取其中图片源个数，即由多少帧图片组成
//    NSMutableArray *frames = [[NSMutableArray alloc] init];
//    for (size_t i = 0; i < frameCout; i++){
//        CGImageRef imageRef = CGImageSourceCreateImageAtIndex(gifSource, i, NULL);//从GIF图片中取出源图片
//        UIImage *image = [UIImage imageWithCGImage:imageRef];
//        CGFloat scale = [[UIScreen mainScreen] scale];
//        UIGraphicsBeginImageContextWithOptions(CGSizeMake(30, 60), NO, scale);
//        [image drawInRect:CGRectMake(0, 0, 30, 60)];
//        UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
//        UIGraphicsEndImageContext();
//        [frames addObject:newImage];
//        CGImageRelease(imageRef);
//    }
//    UIImageView *imageview = [[UIImageView alloc] init];
//    imageview.frame = CGRectMake(0, 0, 50, 50);
//    imageview.animationImages = frames;
//    imageview.animationDuration = 0.7;
//    [imageview startAnimating];
//
//    hud.bezelView.style = MBProgressHUDBackgroundStyleSolidColor;
//    hud.bezelView.backgroundColor = ClearColor;
//    hud.mode = MBProgressHUDModeCustomView;
//    hud.backgroundColor = ClearColor;
//    hud.customView = imageview;
}

+ (void)hideHud {
    [MBProgressHUD hideHUDForView:[UIApplication sharedApplication].keyWindow animated:YES];
}

+ (NSInteger)timeWithString:(NSString *)dateStr formatter:(NSString *)formatter {
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:formatter];
    NSDate *date = [dateFormatter dateFromString:dateStr];
    NSInteger time = (long)[date timeIntervalSince1970];
    return time;
}

+ (NSString *)stringWithTime:(NSInteger)time formatter:(NSString *)formatter {
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:formatter];
    NSDate *date = [NSDate  dateWithTimeIntervalSince1970:time];;
    return [dateFormatter stringFromDate:date];
}

+ (void)setPasteBoardContent:(NSString *)str {
    [[UIPasteboard generalPasteboard] setString:str];
}

+ (NSString *)getPasteBoardContent {
    return [[UIPasteboard generalPasteboard] string];
}

+ (UIImage *)creatQRcodeWithString:(NSString *)codeString size:(CGFloat)size {
    CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    [filter setDefaults];
    NSData *data  = [codeString dataUsingEncoding:NSUTF8StringEncoding];
    [filter setValue:data forKey:@"inputMessage"];
    CIImage *outputImage = [filter outputImage];
    
    CGRect rect = CGRectIntegral(outputImage.extent);
    CGFloat scale = MIN(size/CGRectGetWidth(rect), size/CGRectGetHeight(rect));
    size_t width = CGRectGetWidth(rect) * scale;
    size_t height = CGRectGetHeight(rect) * scale;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
    CGContextRef bitmapRef = CGBitmapContextCreate(nil, width, height, 8, 0, cs, (CGBitmapInfo)kCGImageAlphaNone);
    CIContext *context = [CIContext contextWithOptions:nil];
    CGImageRef bitmapImage = [context createCGImage:outputImage fromRect:rect];
    CGContextSetInterpolationQuality(bitmapRef, kCGInterpolationNone);
    CGContextScaleCTM(bitmapRef, scale, scale);
    CGContextDrawImage(bitmapRef, rect, bitmapImage);
    
    CGImageRef scaledImage = CGBitmapContextCreateImage(bitmapRef);
    CGContextRelease(bitmapRef);
    CGImageRelease(bitmapImage);
    UIImage *codeImage = [UIImage imageWithCGImage:scaledImage];
    
    UIGraphicsBeginImageContext(codeImage.size);
    [codeImage drawInRect:CGRectMake(0, 0, codeImage.size.width, codeImage.size.height)];
//    UIImage *centerImg = ImageWithName(@"app_icon");
//    CGFloat centerW = codeImage.size.width*0.3;
//    CGFloat centerH = centerW;
//    CGFloat centerX = (codeImage.size.width - centerW)*0.5;
//    CGFloat centerY = (codeImage.size.height - centerH)*0.5;
//    [centerImg drawInRect:CGRectMake(centerX, centerY, centerW, centerH)];
    codeImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    
    return codeImage;
}

+ (void)jumpSystemSetting {
    if (@available(iOS 10.0, *)) {
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:^(BOOL success) {
        }];
    } else {
        // Fallback on earlier versions
    }
}
+ (NSString *)stringWithSecond:(NSInteger)time {
    NSString *hour = StrFormat(@"%02ld", time/3600);
    NSString *minute = StrFormat(@"%02ld", (time/60)%60);
    NSString *second = StrFormat(@"%02ld", time%60);
    if ([hour isEqualToString:@"00"]) {
        return StrFormat(@"%@:%@", minute, second);
    }else {
        return StrFormat(@"%@:%@:%@", hour, minute, second);
    }
}
@end
