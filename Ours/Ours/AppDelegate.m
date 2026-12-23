//
//  AppDelegate.m
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "AppDelegate.h"
#import "LanuchManager.h"
#import "PlayerVC.h"

@interface AppDelegate ()

@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    [LanuchManager launch];
    [VC configureWithWindow:self.window];
    [self.window makeKeyAndVisible];
    [[UIApplication sharedApplication] beginReceivingRemoteControlEvents];
    return YES;
}

#pragma mark - 远程控制事件监听
- (BOOL)canBecomeFirstResponder {
    return YES;
}

//锁屏页面按钮回调
- (void)remoteControlReceivedWithEvent:(UIEvent *)event {
    switch (event.subtype) {
        case UIEventSubtypeRemoteControlPlay:
            [PlayVC playOrPause];
            break;
        case UIEventSubtypeRemoteControlPause:
            [PlayVC playOrPause];
            break;
        case UIEventSubtypeRemoteControlNextTrack:
            [PlayVC next];
            break;
        case UIEventSubtypeRemoteControlPreviousTrack:
            [PlayVC previous];
            
        default:
            break;
    }
}

- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(nonnull NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    if([[url absoluteString] hasPrefix:@"HaoPlayer"]) {
        [MusicManager shareMusic];
        return YES;
    }
    return NO;
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
//    [MusicManager shareMusic];
}

/**
 *  程序进入后台，应该是要继续播放
 *
 */
- (void)applicationDidEnterBackground:(UIApplication *)application {
    UIBackgroundTaskIdentifier taskID = [application beginBackgroundTaskWithExpirationHandler:^{
    
    }];
    
    if (taskID != UIBackgroundTaskInvalid) {
        [[UIApplication sharedApplication] endBackgroundTask:taskID];
    }
}

@end
