//
//  OSImagePreView.h
//  Ours
//
//  Created by hao on 2023/3/28.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface OSImagePreView : UIView
@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, copy) ReturnNoneBlock closeBlock;
@end

NS_ASSUME_NONNULL_END
