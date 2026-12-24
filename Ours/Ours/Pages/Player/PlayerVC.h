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
@property (nonatomic, copy, readonly) NSArray<NSString *> *musicIds;
@property (nonatomic, copy, readonly, nullable) NSString *playingMusic;
@property (nonatomic, copy, readonly) NSString *from;
@property (nonatomic, assign, readonly) BOOL isPlaying;
@property (nonatomic, strong, nullable) NSDate *sleepDeadline;

SINGLETON_H(PlayerVC)
- (void)restoreQueue;
- (void)selectTrack:(NSString *)musicID queue:(NSArray *)ids source:(NSString *)source name:(nullable NSString *)name;
- (void)resume;
- (void)pause;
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
