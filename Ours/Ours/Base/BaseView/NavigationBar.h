//
//  NavigationBar.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NavigationBar : UIView

@property (nonatomic, strong) UIButton *leftBtn;
@property (nonatomic, strong) UIButton *rightBtn;
@property (nonatomic, strong) UILabel *midView;
@property (nonatomic, copy) ReturnNoneBlock leftBtnClick;
@property (nonatomic, copy) ReturnNoneBlock rightBtnClick;

- (id)initWithFrame:(CGRect)frame;
- (void)hideLeftBtn;
- (void)showLeftBtn;
- (void)hideRightBtn;
- (void)showRightBtn;

@end

NS_ASSUME_NONNULL_END
