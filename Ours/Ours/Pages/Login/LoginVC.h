//
//  LoginVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface LoginVC : BaseViewController
@property (nonatomic, copy) ReturnBoolBlock loginBLock;
@end

NS_ASSUME_NONNULL_END
