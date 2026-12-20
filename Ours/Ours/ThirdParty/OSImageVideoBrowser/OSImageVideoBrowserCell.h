//
//  OSSendMessageView.h
//  Ours
//
//  Created by hao on 2023/1/13.
//

#import <UIKit/UIKit.h>
#import "OSImageBrowserModel.h"
#import "AVPlayerView.h"
#import "OSImagePreView.h"

NS_ASSUME_NONNULL_BEGIN

@interface OSImageVideoBrowserCell : UICollectionViewCell

@property (nonatomic, strong) UIImage *placeholderImage;//占位图
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) OSImagePreView *browserImageView;
@property (nonatomic, strong) AVPlayerView *playerView;
@property (nonatomic, strong) OSImageBrowserModel *cellModel;
@property (nonatomic, weak) UIView *weakBackgroundView;

//用户单击0，用户双击1，用户下滑上滑退出2
@property (nonatomic, copy) void(^whenTapOneActionClick)(OSImageVideoBrowserCell *cell);
@property (nonatomic, copy) void(^whenTapTwoActionClick)(OSImageVideoBrowserCell *cell);
@property (nonatomic, copy) void(^whenNeedHideAction)(OSImageVideoBrowserCell *cell);
@property (nonatomic, copy) void(^whenChangeBackgroundAlpha)(CGFloat alpha);

@end

NS_ASSUME_NONNULL_END
