//
//  PlayerVC.h
//  Ours
//
//  Created by hao on 2023/3/21.
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

#define PlayVC    [PlayerVC sharedPlayerVC]

@interface PlayerVC : BaseViewController
/**
 *  当前播放列表
 */
@property (nonatomic, copy) NSArray *musicIds;
/**
 *  当前播放
 */
@property (nonatomic, strong) NSString *playingMusic;
/**
 *  播放入口
 */
@property (nonatomic, strong) NSString *from;
/**
 *  是否正在播放
 */
@property (nonatomic, assign) BOOL isPlaying;

SINGLETON_H(PlayerVC)
//播放暂停
- (void)playOrPause;
//下一曲
- (void)next;
//上一曲
- (void)previous;
//调到某个时间点播放
- (void)seekToTime:(double)time;

@end

NS_ASSUME_NONNULL_END
