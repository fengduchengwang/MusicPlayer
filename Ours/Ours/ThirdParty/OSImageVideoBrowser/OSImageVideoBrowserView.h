//
//  OSSendMessageView.h
//  Ours
//
//  Created by hao on 2023/1/13.
//

#import <UIKit/UIKit.h>
#import "OSImageBrowserModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface OSImageVideoBrowserView : UIView

@property (nonatomic, strong) UIImage *placeholderImage;//占位图
@property (nonatomic, strong) NSArray <OSImageBrowserModel *> *images;
@property (nonatomic, assign) NSInteger index;//当前下标，下标不能大于image.count
@property (nonatomic, copy) void (^whenDidShowImageBrowser)(void);
@property (nonatomic, copy) void (^whenDidHideImageBrowser)(void);
@property (nonatomic, copy) void (^whenNeedUpdateIndex)(NSInteger index);
@property (nonatomic, copy) void (^whenChangeBackgroundAlpha)(CGFloat alpha);


- (void)showToView:(UIView *)toView;

- (void)removeShow;

@end

NS_ASSUME_NONNULL_END
