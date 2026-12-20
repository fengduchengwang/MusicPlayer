//
//  FunctionView.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FunctionModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface FunctionView : UIView

@property (nonatomic, copy) ReturnObjectBlock clickBlock;

- (id)initWithFrame:(CGRect)frame;
- (void)loadRouteData:(NSMutableArray *)arr;

@end

NS_ASSUME_NONNULL_END
