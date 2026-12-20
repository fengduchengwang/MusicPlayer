//
//  BaseHtmlView.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BaseHtmlView : UIView
@property (nonatomic, strong) NSString *content;
@property (nonatomic, copy) ReturnNoneBlock loadFinishBlock;
@property (nonatomic, copy) ReturnStrBlock hyperlinkTapBlock;
- (id)initWithFrame:(CGRect)frame;
@end

NS_ASSUME_NONNULL_END
