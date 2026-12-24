//
//  AppDelegate.m
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "AppDelegate.h"
#import "LanuchManager.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [LanuchManager launch];
    return YES;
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
