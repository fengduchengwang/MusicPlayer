//
//  AppDelegate.m
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "AppDelegate.h"
#import "LanuchManager.h"
#import "PlayerVC.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [LanuchManager launch];
    [application beginReceivingRemoteControlEvents];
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
            [PlayVC resume];
            break;
        case UIEventSubtypeRemoteControlPause:
            [PlayVC pause];
            break;
        case UIEventSubtypeRemoteControlTogglePlayPause:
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

@end

@interface PlayerSceneDelegate : UIResponder <UIWindowSceneDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation PlayerSceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session
      options:(UISceneConnectionOptions *)connectionOptions {
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    // 页面初始化时就会读取主窗口的安全区。
    AppDelegate *appDelegate = (AppDelegate *)UIApplication.sharedApplication.delegate;
    appDelegate.window = self.window;
    [VC configureWithWindow:self.window];
    [self.window makeKeyAndVisible];
    [self scene:scene openURLContexts:connectionOptions.URLContexts];
}

- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)contexts {
    for (UIOpenURLContext *context in contexts) {
        if ([context.URL.scheme.lowercaseString isEqualToString:@"haoplayer"]) {
            [MusicManager shareMusic];
            break;
        }
    }
}

/**
 *  程序进入后台，应该是要继续播放
 *
 */
- (void)sceneDidBecomeActive:(UIScene *)scene {
    [MusicManager shareMusic];
}

- (void)sceneDidEnterBackground:(UIScene *)scene {
    UIApplication *application = UIApplication.sharedApplication;
    UIBackgroundTaskIdentifier taskID = [application beginBackgroundTaskWithExpirationHandler:^{
    
    }];
    
    if (taskID != UIBackgroundTaskInvalid) {
        [[UIApplication sharedApplication] endBackgroundTask:taskID];
    }
}

@end
