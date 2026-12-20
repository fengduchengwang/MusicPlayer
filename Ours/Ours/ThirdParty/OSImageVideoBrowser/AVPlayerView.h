//
//  AVPlayerView.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AVPlayerView : UIView
@property (nonatomic, copy) NSString *urlString;
@property (nonatomic, strong) NSURL *url;
@property (nonatomic, assign) BOOL isMuted;
@property (nonatomic, assign) BOOL showBottom;
@property (nonatomic, copy) ReturnNoneBlock closeBlock;
- (id)initWithFrame:(CGRect)frame;
- (void)loadPlayer;
- (void)play;
- (void)pause;
/// 停止播放并复位 UI（切换页面、复用 cell 时调用）
- (void)stopPlayback;
@end

NS_ASSUME_NONNULL_END
