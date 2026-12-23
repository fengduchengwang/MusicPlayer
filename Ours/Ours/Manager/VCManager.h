//
//  VCManager.h
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "BaseViewController.h"
#import "BaseTabBarController.h"

#define VC    [VCManager sharedVCManager]

@interface VCManager : NSObject


SINGLETON_H(VCManager)

//配置Window
- (void)configureWithWindow:(UIWindow *)window;

//回到主页面
- (void)showRootViewController;
- (void)showRootViewControllerAnimated:(BOOL)animated;
/**
 *  返回上一界面
 *   @param animated 是否需要动画
 *   @return 当前界面
*/
- (BaseViewController *)popViewControllerWithAnimated:(BOOL)animated;
- (BaseViewController *)popViewController;

/**
 *  返回到指定的界面
 *
 *  @param viewController  指定的界面对象
 *  @param notFoundBlock   未找到指定的对象，执行该block
 *
 *  @return pop出的数组
 */
- (NSArray *)popToViewController:(UIViewController *)viewController notFoundBlock:(void(^)(void))notFoundBlock;
- (NSArray *)popToViewController:(UIViewController *)viewController;

/**
 *  返回到指定的界面
 *
 *  @param viewControllerName 指定的界面
 *  @param notFoundBlock      未知道指定的界面，执行该block
 *
 *  @return pop出的数组
 */
- (NSArray *)popToViewControllerWithName:(NSString *)viewControllerName notFoundBlock:(void(^)(void))notFoundBlock animated:(BOOL)animated;
- (NSArray *)popToViewControllerWithName:(NSString *)viewControllerName;
- (NSArray *)popToViewControllerWithName:(NSString *)viewControllerName animated:(BOOL)animated;

/**
 *  根据类进行界面跳转
 *
 *  @param viewControllerName 目标类名字符串
 *  @param dic                传递的参数
 *  @param animated           是否显示动画
 *
 *  @return UIViewController 要显示的VC对象
 */
- (BaseViewController *)showViewControllerWithName:(NSString *)viewControllerName param:(NSDictionary *)dic animated:(BOOL)animated;

- (BaseViewController *)showViewControllerWithName:(NSString *)viewControllerName;

- (BaseViewController *)showViewControllerWithName:(NSString *)viewControllerName param:(NSDictionary *)dic;

- (BaseViewController *)showViewControllerWithName:(NSString *)viewControllerName animated:(BOOL)animated;

//移除某个viewController
- (void)removeViewController:(UIViewController *)viewController;

//顶层ViewController
- (BaseViewController *)topViewController;

//tabBar当前选中的viewController
- (BaseViewController *)selectedTabVC;

 //tabBar当前选中的viewController的类名
- (NSString *)selectedTabVCName;

//切换tabBar
- (void)switchTabAtIndex:(NSUInteger)index;
- (void)switchTabAtIndex:(NSUInteger)index param:(NSDictionary *)dic;

//tabBar选中的index
- (NSInteger)tabBarSelectedIndex;

//模态视图
- (void)presentViewController:(UIViewController *)viewControllerToPresent animated: (BOOL)flag completion:(ReturnNoneBlock)completion;

@end
