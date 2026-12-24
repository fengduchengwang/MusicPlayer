//
//  VCManager.m
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "VCManager.h"
#import "BaseNavigationController.h"

@interface VCManager() <UITabBarControllerDelegate>

@property (nonatomic, strong) BaseNavigationController *navigationController; // 程序全局的navigationController
@property (nonatomic, strong) BaseTabBarController *tabBarController;// 程序全局的tabBarController

@end

@implementation VCManager

SINGLETON_M(VCManager)

- (id)init{
    self = [super init];
    if (self) {
        [self createTabAndNav];
    }
    return self;
}

- (void)createTabAndNav{
    self.tabBarController = [[BaseTabBarController alloc] init];
    self.tabBarController.delegate = self;
    self.navigationController = [[BaseNavigationController alloc] initWithRootViewController:self.tabBarController];
    self.navigationController.navigationBarHidden = YES;
}

- (void)configureWithWindow:(UIWindow *)window{
    window.rootViewController = self.navigationController;
    window.backgroundColor = BGColor;
}


- (void)showRootViewController{
    [self showRootViewControllerAnimated:YES];
}

- (void)showRootViewControllerAnimated:(BOOL)animated{
    [self.navigationController popToViewController:self.tabBarController animated:animated];
}

- (BaseViewController *)popViewController{
    return [self popViewControllerWithAnimated:YES];
}

- (BaseViewController *)popViewControllerWithAnimated:(BOOL)animated{
    if (self.navigationController.viewControllers.count == 0) {
        return nil;
    }
    
    UIViewController *viewController = [self.navigationController popViewControllerAnimated:animated];
    if (![viewController isKindOfClass:[BaseViewController class]]) {
        return nil;
    }
    
    return (BaseViewController *)viewController;
}

- (NSArray *)popToViewController:(UIViewController *)viewController {
    return [self popToViewController:viewController notFoundBlock:NULL];
}

- (NSArray *)popToViewController:(UIViewController *)viewController notFoundBlock:(void(^)(void))notFoundBlock {
    if ((!viewController)||(![viewController isKindOfClass:UIViewController.self])) {
        return nil;
    }
    
    NSArray *viewControllers = self.navigationController.viewControllers;
    for (UIViewController *vc in [viewControllers reverseObjectEnumerator]) {
        if (vc == viewController) {
            return [self.navigationController popToViewController:viewController animated:YES];
        } else if ([vc isEqual:self.tabBarController]) {
            NSArray *views = self.tabBarController.viewControllers;
            for (UIViewController* tabVC in views) {
                if (tabVC == viewController) {
                    return [self.navigationController popToViewController:self.tabBarController animated:YES];
                }
            }
        }
    }
    
    if (notFoundBlock) {
        notFoundBlock();
    }
    
    return nil;
}

- (NSArray *)popToViewControllerWithName:(NSString *)viewControllerName {
    return [self popToViewControllerWithName:viewControllerName notFoundBlock:NULL animated:YES];
}

- (NSArray *)popToViewControllerWithName:(NSString *)viewControllerName animated:(BOOL)animated {
    return [self popToViewControllerWithName:viewControllerName notFoundBlock:NULL animated:animated];
}

- (NSArray *)popToViewControllerWithName:(NSString *)viewControllerName notFoundBlock:(void(^)(void))notFoundBlock animated:(BOOL)animated {
    if ([Tools isBlankString:viewControllerName]) {
        return nil;
    }
    
    NSArray *viewControllers = self.navigationController.viewControllers;
    for (UIViewController *viewController in [viewControllers reverseObjectEnumerator]) {
        NSString *tempName = NSStringFromClass([viewController class]);
        if ([tempName isEqualToString:viewControllerName]) {
            return [self.navigationController popToViewController:viewController animated:animated];
        } else if ([viewController isEqual:self.tabBarController]) {
            NSArray *views = self.tabBarController.viewControllers;
            for (UIViewController* tabView in views) {
                if ([viewControllerName isEqualToString:NSStringFromClass([tabView class])]) {
                    return [self.navigationController popToViewController:self.tabBarController animated:animated];
                }
            }
        }
    }
    
    if (notFoundBlock) {
        notFoundBlock();
    }
    
    return nil;
}

- (BaseViewController *)topViewController{
    UIViewController *topViewController = self.navigationController.topViewController;
    if ([topViewController isKindOfClass:[UITabBarController class]]) {
        return [self selectedTabVC];
    }
    
    if (![topViewController isKindOfClass:[BaseViewController class]]) {
        return nil;
    }
    
    return (BaseViewController *)topViewController;
}

- (BaseViewController *)showViewControllerWithName:(NSString *)viewControllerName{
    return [self showViewControllerWithName:viewControllerName animated:YES];
}

- (BaseViewController *)showViewControllerWithName:(NSString *)viewControllerName param:(NSDictionary *)dic{
    return [self showViewControllerWithName:viewControllerName param:dic animated:YES];
}

- (BaseViewController *)showViewControllerWithName:(NSString *)viewControllerName animated:(BOOL)animated{
    return [self showViewControllerWithName:viewControllerName param:nil animated:animated];
}

- (BaseViewController *)showViewControllerWithName:(NSString *)viewControllerName param:(NSDictionary *)dic animated:(BOOL)animated{
    BaseViewController *viewController = [self createViewController:viewControllerName param:dic];
    if (!viewController) {
        return nil;
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self showViewController:viewController animated:animated];
    });
    
    return viewController;
}

- (void)showViewController:(UIViewController *)viewController animated:(BOOL)animated{
    [self.navigationController pushViewController:viewController animated:animated];
}



- (BaseViewController *)createViewController:(NSString *)viewControllerName param:(NSDictionary *)dic{
    if ([Tools isBlankString:viewControllerName]) {
        return nil;
    }
    
    Class targetClass = NSClassFromString(viewControllerName);
    if (!targetClass) {
        return nil;
    }
    
    BaseViewController *viewController = [[targetClass alloc] init];
    if (!viewController || ![viewController isKindOfClass:[BaseViewController class]]) {
        return nil;
    }
    
    viewController.paramDic = dic;
    [self checkParamDic:viewController];
    return viewController;
}

- (void)checkParamDic:(BaseViewController *)targetViewController{
    if (!targetViewController.paramDic) {
        return;
    }
    
    [targetViewController.paramDic enumerateKeysAndObjectsUsingBlock:^(id key, id obj, BOOL *stop) {
        if (![key isKindOfClass:[NSString class]] || ![key length]) {
            return;
        }
        
        NSString *upperKey = [key stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:[[key substringToIndex:1] uppercaseString]];
        
        SEL setMethod = NSSelectorFromString([NSString stringWithFormat:@"set%@:", upperKey]);
        if (![targetViewController respondsToSelector:setMethod]) {
            return;
        }
        
        [targetViewController setValue:obj forKeyPath:key];
    }];
}

- (void)switchTabAtIndex:(NSUInteger)index{
    [self switchTabAtIndex:index param:nil];
}

- (void)switchTabAtIndex:(NSUInteger)index param:(NSDictionary *)dic {
    if (self.tabBarController) {
        [self.tabBarController setSelectedIndex:index param:dic];
        [self showRootViewControllerAnimated:NO];
    }
}

- (NSInteger)tabBarSelectedIndex{
    return self.tabBarController.selectedIndex;
}

- (BaseViewController *)selectedTabVC{
    if (!self.tabBarController) {
        return nil;
    }
    
    UIViewController *viewController = self.tabBarController.selectedViewController;
    if (![viewController isKindOfClass:[BaseViewController class]]) {
        return nil;
    }
    return (BaseViewController *)viewController;
}

- (NSString *)selectedTabVCName{
    BaseViewController *viewController = [self selectedTabVC];
    if (!viewController) {
        return nil;
    }
    return NSStringFromClass([viewController class]);
}

#pragma mark - UITabBarControllerDelegate
- (BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectViewController:(UIViewController *)viewController{
    return YES;
}

- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController{

}

- (void)removeViewController:(UIViewController *)viewController{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSMutableArray *subViewControllers = [self.navigationController.viewControllers mutableCopy];
        [subViewControllers removeObject:viewController];
        self.navigationController.viewControllers = subViewControllers;
    });
}

- (void)presentViewController:(UIViewController *)viewControllerToPresent animated: (BOOL)flag completion:(ReturnNoneBlock)completion {
    UIViewController *presenter = self.topViewController;
    while (presenter.presentedViewController && !presenter.presentedViewController.isBeingDismissed) {
        presenter = presenter.presentedViewController;
    }
    UIPopoverPresentationController *popover = viewControllerToPresent.popoverPresentationController;
    if (popover && !popover.sourceView && !popover.barButtonItem) {
        popover.sourceView = presenter.view;
        popover.sourceRect = CGRectMake(CGRectGetMidX(presenter.view.bounds), CGRectGetMidY(presenter.view.bounds), 1, 1);
        popover.permittedArrowDirections = 0;
    }
    [presenter presentViewController:viewControllerToPresent animated:flag completion:completion];
}

@end
