//
//  LanuchManager.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "LanuchManager.h"
#import "SignModel.h"

@implementation LanuchManager

+ (void)launch {
    SignModel *sign = [CacheManager objectForKey:@"sign"];
    if (sign) {
        if (sign.token.length > 0 && sign.appId.length > 0) {
            App.user.isLogin = YES;
        }else {
            App.user.isLogin = NO;
        }
    }else {
        App.user.isLogin = NO;
    }
    [self createFilePath];
}

+ (void)createFilePath {
    NSString *musicDirectory = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/music"];
    BOOL fileExists = [[NSFileManager defaultManager] fileExistsAtPath:musicDirectory isDirectory:nil];
    if (!fileExists) {
        NSLog(@"音频文件夹不存在");
        NSError *error = nil;
        [[NSFileManager defaultManager] createDirectoryAtPath:musicDirectory withIntermediateDirectories:YES attributes:nil error:&error];
        if (error) {
            NSLog(@"文件夹创建失败errorInfo=%@",error.description);
        } else {
            NSLog(@"文件夹创建成功");
        }
    }
    NSString *lrcDirectory = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/lrc"];
    BOOL lrcFileExists = [[NSFileManager defaultManager] fileExistsAtPath:lrcDirectory isDirectory:nil];
    if (!lrcFileExists) {
        NSLog(@"lrc文件夹不存在");
        NSError *error = nil;
        [[NSFileManager defaultManager] createDirectoryAtPath:lrcDirectory withIntermediateDirectories:YES attributes:nil error:&error];
        if (error) {
            NSLog(@"文件夹创建失败errorInfo=%@",error.description);
        } else {
            NSLog(@"文件夹创建成功");
        }
    }
    
    NSString *imageDirectory = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/image"];
    BOOL imageFileExists = [[NSFileManager defaultManager] fileExistsAtPath:imageDirectory isDirectory:nil];
    if (!imageFileExists) {
        NSError *error = nil;
        [[NSFileManager defaultManager] createDirectoryAtPath:imageDirectory withIntermediateDirectories:YES attributes:nil error:&error];
    }
    
    NSString *videoDirectory = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/video"];
    BOOL videoFileExists = [[NSFileManager defaultManager] fileExistsAtPath:videoDirectory isDirectory:nil];
    if (!videoFileExists) {
        NSError *error = nil;
        [[NSFileManager defaultManager] createDirectoryAtPath:videoDirectory withIntermediateDirectories:YES attributes:nil error:&error];
    }
    
    NSString *audioDirectory = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/audio"];
    BOOL audioFileExists = [[NSFileManager defaultManager] fileExistsAtPath:audioDirectory isDirectory:nil];
    if (!audioFileExists) {
        NSError *error = nil;
        [[NSFileManager defaultManager] createDirectoryAtPath:audioDirectory withIntermediateDirectories:YES attributes:nil error:&error];
    }

}

@end
