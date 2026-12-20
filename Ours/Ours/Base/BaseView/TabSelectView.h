//
//  TabSelectView.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TabSelectView : UIView

@property (nonatomic, strong) UIColor *selectTextColor;
@property (nonatomic, strong) UIColor *unselectTextColor;
@property (nonatomic, assign) BOOL showBottomLine;
@property (nonatomic, copy) NSString *type;
@property (nonatomic, copy) ReturnIntBlock clickBlock;
@property (nonatomic, assign) NSInteger selectIndex;
@property (nonatomic, copy) NSArray *dataArr;

- (id)initWithFrame:(CGRect)frame;
- (void)showTitles:(NSArray *)arr selectIndex:(NSInteger)index;
- (void)showTitles:(NSArray *)arr selectIndex:(NSInteger)index withPanScreenItemCount:(NSInteger)itemCount;

@end

NS_ASSUME_NONNULL_END
