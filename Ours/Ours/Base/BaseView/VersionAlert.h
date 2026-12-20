//
//  VersionAlert.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface VersionAlert : UIView
@property (nonatomic, copy) ReturnNoneBlock sureBlock;
@property (nonatomic, copy) ReturnNoneBlock cancelBlock;
- (id)initWithDic:(NSMutableDictionary *)dic;
- (void)show;
- (void)hide;
@end

NS_ASSUME_NONNULL_END
