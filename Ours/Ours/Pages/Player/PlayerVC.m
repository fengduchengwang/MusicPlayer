//
//  PlayerVC.m
//  Ours
//
//  Created by hao on 2023/3/21.
//

#import "PlayerVC.h"
#import "MusicModel.h"
#import "LrcView.h"
#import <MediaPlayer/MediaPlayer.h>

@interface PlayerVC () <AVAudioPlayerDelegate, UIGestureRecognizerDelegate>

@property (nonatomic, strong) AVAudioPlayer *player;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) BOOL isInterruption;
@property (nonatomic, assign) BOOL visible;
@property (nonatomic, assign) BOOL scrubbing;
@property (nonatomic, assign, readwrite) BOOL isPlaying;
@property (nonatomic, copy, readwrite) NSArray<NSString *> *musicIds;
@property (nonatomic, copy, readwrite) NSString *playingMusic;
@property (nonatomic, copy, readwrite) NSString *from;
@property (nonatomic, copy) NSString *sourceName;
@property (nonatomic, assign) NSInteger mode;
@property (nonatomic, strong) MPMediaItemArtwork *artwork;
/**
 *  歌词
 */
@property (nonatomic, strong) LrcView *lrcView;
/**
 *  暂停\播放按钮
 */
@property (strong, nonatomic) UIButton *playBtn;
/**
 *  整首歌是多长时间
 */
@property (strong, nonatomic) UILabel *totalTimeLabel;
/**
 *  歌曲进度颜色背景灰色
 */
@property (strong, nonatomic) UIView *progressBg;
/**
 *  歌曲进度蓝色
 */
@property (strong, nonatomic) UIView *progressView;
/**
 *  歌曲滑块，中间可拖动的进度块
 */
@property (strong, nonatomic) UIButton *slider;
/**
 *  滑块上面显示当前时间的label
 */
@property (strong, nonatomic) UILabel *progressLabel;
/**
 *  底部功能栏
 */
@property (strong, nonatomic) UIView *bottomView;
/**
 *  歌词的容器
 */
@property (strong, nonatomic) UIView *topView;
/**
 *  上一曲
 */
@property (strong, nonatomic) UIButton *lastBtn;
/**
 *  下一曲
 */
@property (strong, nonatomic) UIButton *nextBtn;
/**
 *  收藏
 */
@property (strong, nonatomic) UIButton *likeBtn;
/**
 *  模式（循环，随机，单曲）
 */
@property (strong, nonatomic) UIButton *modeBtn;

@property (nonatomic, copy) NSArray *randomMusicIds;


@end

@implementation PlayerVC

SINGLETON_M(PlayerVC)

- (instancetype)init {
    if ((self = [super init])) {
        NSInteger mode = [CacheManager intValueForKey:@"PlayMode"];
        _mode = (mode >= 0 && mode <= 2) ? mode : 0;
        _musicIds = @[];
        _from = @"Home";
        [self registerRemoteCommands];
        NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
        [center addObserver:self selector:@selector(interruption:) name:AVAudioSessionInterruptionNotification object:nil];
        [center addObserver:self selector:@selector(routeChanged:) name:AVAudioSessionRouteChangeNotification object:nil];
        [center addObserver:self selector:@selector(libraryChanged:) name:@"MusicListUpdate" object:nil];
        [center addObserver:self selector:@selector(libraryChanged:) name:@"LikeListUpdate" object:nil];
        [center addObserver:self selector:@selector(libraryChanged:) name:@"SongListUpdate" object:nil];
        [center addObserver:self selector:@selector(playlistRenamed:) name:@"PlaylistRenamed" object:nil];
        [center addObserver:self selector:@selector(lyricsUpdated:) name:@"LyricsUpdated" object:nil];
        [center addObserver:self selector:@selector(refreshTimer) name:UIApplicationDidBecomeActiveNotification object:nil];
        [center addObserver:self selector:@selector(stopTimer) name:UIApplicationDidEnterBackgroundNotification object:nil];
    }
    return self;
}

// 播放器是单例。锁屏、控制中心和耳机共用这组指令，切歌时不重复注册。
- (void)registerRemoteCommands {
    MPRemoteCommandCenter *center = MPRemoteCommandCenter.sharedCommandCenter;
    for (MPRemoteCommand *command in @[center.playCommand, center.pauseCommand, center.togglePlayPauseCommand,
                                       center.previousTrackCommand, center.nextTrackCommand, center.changePlaybackPositionCommand]) {
        [command addTarget:self action:@selector(handleRemoteCommand:)];
    }
    center.changePlaybackPositionCommand.enabled = NO;
}

- (BOOL)canSeek {
    NSTimeInterval duration = self.player.duration;
    return isfinite(duration) && duration > 0;
}

- (MPRemoteCommandHandlerStatus)handleRemoteCommand:(MPRemoteCommandEvent *)event {
    if (!NSThread.isMainThread) {
        __block MPRemoteCommandHandlerStatus status;
        dispatch_sync(dispatch_get_main_queue(), ^{
            status = [self handleRemoteCommand:event];
        });
        return status;
    }
    if (!self.playingMusic.length) return MPRemoteCommandHandlerStatusNoActionableNowPlayingItem;
    MPRemoteCommandCenter *center = MPRemoteCommandCenter.sharedCommandCenter;
    MPRemoteCommand *command = event.command;
    if (command == center.changePlaybackPositionCommand) {
        if (![self canSeek]) return MPRemoteCommandHandlerStatusNoActionableNowPlayingItem;
        NSTimeInterval time = ((MPChangePlaybackPositionCommandEvent *)event).positionTime;
        if (!isfinite(time)) return MPRemoteCommandHandlerStatusCommandFailed;
        [self seekToTime:time];
    } else if (command == center.playCommand) {
        [self resume];
    } else if (command == center.pauseCommand) {
        [self pause];
    } else if (command == center.togglePlayPauseCommand) {
        [self playOrPause];
    } else if (command == center.previousTrackCommand) {
        [self previous];
    } else if (command == center.nextTrackCommand) {
        [self next];
    } else {
        return MPRemoteCommandHandlerStatusCommandFailed;
    }
    return self.player ? MPRemoteCommandHandlerStatusSuccess : MPRemoteCommandHandlerStatusCommandFailed;
}

- (void)restoreQueue {
    NSDictionary *state = [NSUserDefaults.standardUserDefaults dictionaryForKey:@"PlayerQueue"];
    NSArray *all = MusicManager.getAllMusicIds;
    NSString *last = state ? state[@"track"] : [CacheManager objectForKey:@"LastPlayingMusic"];
    NSString *source = state ? state[@"source"] : [CacheManager objectForKey:@"LastPlayFrom"];
    NSArray *saved = state ? state[@"ids"] : [CacheManager objectForKey:@"LastPlayMusicIds"];
    self.from = [source isKindOfClass:NSString.class] && source.length ? source : @"Home";
    self.sourceName = state[@"name"];
    NSSet *valid = [NSSet setWithArray:all];
    NSMutableOrderedSet *queue = [NSMutableOrderedSet orderedSet];
    if ([saved isKindOfClass:NSArray.class]) {
        for (NSString *key in saved) if ([valid containsObject:key]) [queue addObject:key];
    }
    if (![last isKindOfClass:NSString.class] || ![queue containsObject:last] || [self.from isEqualToString:@"Home"]) {
        self.from = @"Home";
        self.musicIds = all;
    } else {
        self.musicIds = queue.array;
    }
    self.playingMusic = last && [valid containsObject:last] ? last : self.musicIds.firstObject;
    [self resetShuffle];
    // 恢复选择不创建播放器，也不抢占正在使用的音频会话。
    [self refreshTrack];
}

- (void)persistQueue {
    NSArray *savedIDs = [self.from isEqualToString:@"Home"] ? @[] : self.musicIds;
    [NSUserDefaults.standardUserDefaults setObject:@{@"ids":savedIDs, @"track":self.playingMusic ?: @"",
        @"source":self.from, @"name":self.sourceName ?: @""} forKey:@"PlayerQueue"];
}

- (void)playlistRenamed:(NSNotification *)note {
    if (![self.from isEqualToString:@"Custom"] || ![self.sourceName isEqual:note.object]) return;
    self.sourceName = note.userInfo[@"name"];
    self.musicIds = [MusicManager getSongListWithName:self.sourceName];
    [self resetShuffle];
    [self persistQueue];
}

- (void)libraryChanged:(NSNotification *)note {
    NSArray *queue = self.musicIds;
    if ([note.name isEqualToString:@"LikeListUpdate"]) {
        _likeBtn.selected = [MusicManager musicIsLike:self.playingMusic];
        if (![self.from isEqualToString:@"Like"]) return;
        queue = MusicManager.getLikeMusicIds;
    } else if ([note.name isEqualToString:@"SongListUpdate"]) {
        if (![self.from isEqualToString:@"Custom"] || !self.sourceName.length) return;
        queue = [MusicManager getSongListWithName:self.sourceName];
    } else if ([self.from isEqualToString:@"Home"]) {
        queue = MusicManager.getAllMusicIds;
    } else if (note.object) {
        NSMutableArray *remaining = [self.musicIds mutableCopy];
        [remaining removeObject:note.object];
        queue = remaining;
    }
    if (![queue isEqualToArray:self.musicIds]) {
        self.musicIds = queue;
        [self resetShuffle];
    }
    if (!self.playingMusic || [self.playingMusic isEqual:note.object]) {
        [self clearPlayer];
        if (!queue.count) {
            self.from = @"Home";
            self.musicIds = MusicManager.getAllMusicIds;
            [self resetShuffle];
        }
        self.playingMusic = self.musicIds.firstObject;
    }
    [self persistQueue];
    [self refreshTrack];
}

- (void)selectTrack:(NSString *)musicID queue:(NSArray *)ids source:(NSString *)source name:(NSString *)name {
    if (![ids containsObject:musicID] || ![MusicManager getMusicWithId:musicID]) {
        [Tools showToast:@"歌曲信息不可用"];
        return;
    }
    self.from = source;
    self.sourceName = name;
    if (![self.musicIds isEqualToArray:ids]) {
        self.musicIds = ids;
        [self resetShuffle];
    }
    if (![musicID isEqualToString:self.playingMusic]) [self clearPlayer];
    self.playingMusic = musicID;
    [self persistQueue];
    [self resume];
}

- (void)interruption:(NSNotification *)note {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([note.userInfo[AVAudioSessionInterruptionTypeKey] unsignedIntegerValue] == AVAudioSessionInterruptionTypeBegan) {
            if (!self.isPlaying) return;
            [self pause];
            self.isInterruption = YES;
        } else {
            BOOL resume = self.isInterruption && ([note.userInfo[AVAudioSessionInterruptionOptionKey] unsignedIntegerValue] &
                                                   AVAudioSessionInterruptionOptionShouldResume);
            self.isInterruption = NO;
            if (resume) [self resume];
        }
    });
}

- (void)routeChanged:(NSNotification *)note {
    if ([note.userInfo[AVAudioSessionRouteChangeReasonKey] unsignedIntegerValue] == AVAudioSessionRouteChangeReasonOldDeviceUnavailable) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self pause]; });
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.visible = YES;
    [self refreshTrack];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.visible = NO;
    self.scrubbing = NO;
    [self stopTimer];
}

- (void)loadView {
    [super loadView];
    [self loadUI];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    self.navigationController.interactivePopGestureRecognizer.delegate = self;
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    return self.navigationController.viewControllers.count > 1;
}

- (void)loadUI {
    self.contentView.scrollEnabled = NO;
    [self.contentView addSubview:self.topView];
    [self.topView addSubview:self.lrcView];
    [self.contentView addSubview:self.bottomView];
    [self.bottomView addSubview:self.progressBg];
    [self.bottomView addSubview:self.progressView];
    [self.bottomView addSubview:self.slider];
    [self.bottomView addSubview:self.progressLabel];
    [self.bottomView addSubview:self.totalTimeLabel];
    [self.bottomView addSubview:self.playBtn];
    [self.bottomView addSubview:self.lastBtn];
    [self.bottomView addSubview:self.nextBtn];
    [self.bottomView addSubview:self.likeBtn];
    [self.bottomView addSubview:self.modeBtn];
    self.lastBtn.accessibilityLabel = @"上一首";
    self.nextBtn.accessibilityLabel = @"下一首";
    self.progressView.userInteractionEnabled = NO;
    self.slider.accessibilityLabel = @"播放进度";
}

- (UIView *)topView {
    if (!_topView) {
        _topView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, self.contentView.height - 200 - SafeAreaBottomHeight)];
        _topView.backgroundColor = UIColor.whiteColor;
    }
    return _topView;
}

- (LrcView *)lrcView {
    if (!_lrcView) {
        _lrcView = [[LrcView alloc] initWithFrame:self.topView.bounds];
    }
    return _lrcView;
}

- (UIButton *)likeBtn {
    if (!_likeBtn) {
        _likeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _likeBtn.frame = CGRectMake(ScreenWidth - LeftMargin - 50, 100, 50, 50);
        [_likeBtn setImage:ImageWithName(@"ic_music_unlike") forState:UIControlStateNormal];
        [_likeBtn setImage:ImageWithName(@"ic_music_like") forState:UIControlStateSelected];
        [_likeBtn addTarget:self action:@selector(likeBtnAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _likeBtn;
}

- (UIButton *)modeBtn {
    if (!_modeBtn) {
        _modeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_modeBtn setAdjustsImageWhenHighlighted:NO];
        _modeBtn.tag = 0;
        _modeBtn.frame = CGRectMake(LeftMargin, 100, 50, 50);
        [_modeBtn addTarget:self action:@selector(modeBtnAction:) forControlEvents:UIControlEventTouchUpInside];
        
        [self updateModeButton];
    }
    return _modeBtn;
}

- (UIButton *)nextBtn {
    if (!_nextBtn) {
        _nextBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _nextBtn.frame = CGRectMake(ScreenWidth/2 + 40, 100, 80, 50);
        [_nextBtn setImage:ImageWithName(@"next") forState:UIControlStateNormal];
        [_nextBtn addTarget:self action:@selector(next) forControlEvents:UIControlEventTouchUpInside];
    }
    return _nextBtn;
}

- (UIButton *)lastBtn {
    if (!_lastBtn) {
        _lastBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _lastBtn.frame = CGRectMake(ScreenWidth/2 - 120, 100, 80, 50);
        [_lastBtn setImage:ImageWithName(@"previous") forState:UIControlStateNormal];
        [_lastBtn addTarget:self action:@selector(previous) forControlEvents:UIControlEventTouchUpInside];
    }
    return _lastBtn;
}

- (UIButton *)playBtn {
    if (!_playBtn) {
        _playBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _playBtn.frame = CGRectMake(ScreenWidth/2 - 40, 100, 80, 50);
        [_playBtn setImage:ImageWithName(@"play") forState:UIControlStateNormal];
        [_playBtn setImage:ImageWithName(@"pause") forState:UIControlStateSelected];
        [_playBtn addTarget:self action:@selector(playOrPause) forControlEvents:UIControlEventTouchUpInside];
    }
    return _playBtn;
}


- (UILabel *)progressLabel {
    if (!_progressLabel) {
        _progressLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 40, 60, 22)];
        _progressLabel.font = FONT(12);
        _progressLabel.textColor = TextBlackColor;
        _progressLabel.textAlignment = NSTextAlignmentCenter;
        _progressLabel.text = @"00:00";
    }
    return _progressLabel;
}

- (UILabel *)totalTimeLabel {
    if (!_totalTimeLabel) {
        _totalTimeLabel = [[UILabel alloc] initWithFrame:CGRectMake(ScreenWidth - 60, 40, 60, 22)];
        _totalTimeLabel.font = FONT(12);
        _totalTimeLabel.text = @"00:00";
        _totalTimeLabel.textAlignment = NSTextAlignmentCenter;
        _totalTimeLabel.textColor = TextBlackColor;
    }
    return _totalTimeLabel;
}

- (UIView *)progressView {
    if (!_progressView) {
        _progressView = [[UIView alloc] initWithFrame:CGRectMake(65, 50, 0, 3)];
        _progressView.centerY = _progressBg.centerY;
        _progressView.backgroundColor = MainColor;
    }
    return _progressView;
}

- (UIView *)progressBg {
    if (!_progressBg) {
        _progressBg = [[UIView alloc] initWithFrame:CGRectMake(65, 40, ScreenWidth - 130, 20)];
        UIView *line = [[UIView alloc] initWithFrame:CGRectMake(0, 8.5, _progressBg.width, 3)];
        line.backgroundColor = COLORA(136, 191, 243, 0.2);
        [_progressBg addSubview:line];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapProgressView:)];
        [_progressBg addGestureRecognizer:tap];
    }
    return _progressBg;
}

- (UIButton *)slider {
    if (!_slider) {
        _slider = [[UIButton alloc] initWithFrame:CGRectMake(65, 30, 44, 44)];
        _slider.centerX = _progressBg.x;
        _slider.centerY = _progressBg.centerY;
        UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(18, 18, 8, 8)];
        dot.backgroundColor = UIColor.whiteColor;
        [dot showShadow:MainColor radius:4];
        [_slider addSubview:dot];
        
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panSlider:)];
        [_slider addGestureRecognizer:pan];
    }
    return _slider;
}

- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, self.contentView.height - 200 - SafeAreaBottomHeight, ScreenWidth, 200 + SafeAreaBottomHeight)];
        _bottomView.backgroundColor = UIColor.whiteColor;
        _bottomView.clipsToBounds = NO;
        _bottomView.layer.shadowRadius = 5;
        
        UIView *clearView = [[UIView alloc] initWithFrame:CGRectMake(0, -30, ScreenWidth, 30)];
        [_bottomView addSubview:clearView];
        CAGradientLayer *gradient = [CAGradientLayer layer];
        gradient.frame = clearView.bounds;
        gradient.colors = @[(id)COLORA(255, 255, 255, 0).CGColor, (id)UIColor.whiteColor.CGColor];
        gradient.startPoint = CGPointMake(0, 0);
        gradient.endPoint = CGPointMake(0, 1);
        [clearView.layer insertSublayer:gradient atIndex:0];
        
    }
    return _bottomView;
}

- (void)clearPlayer {
    self.isInterruption = NO;
    self.isPlaying = NO;
    self.scrubbing = NO;
    [self stopTimer];
    self.player.delegate = nil;
    [self.player stop];
    self.player = nil;
    self.artwork = nil;
}

- (void)resume {
    self.isInterruption = NO;
    MusicModel *music = [MusicManager getMusicWithId:self.playingMusic];
    if (!music) {
        [Tools showToast:@"请先选择歌曲"];
        return;
    }
    if (!self.player) {
        NSString *path = [App.musicPath stringByAppendingPathComponent:music.filename];
        self.player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:path] error:nil];
        self.player.delegate = self;
    }
    if (!self.player.isPlaying) {
        AVAudioSession *session = AVAudioSession.sharedInstance;
        self.isPlaying = self.player.duration > 0 &&
            [session setCategory:AVAudioSessionCategoryPlayback error:nil] &&
            [session setActive:YES error:nil] && [self.player play];
        if (!self.isPlaying) {
            [self clearPlayer];
            [session setActive:NO withOptions:AVAudioSessionSetActiveOptionNotifyOthersOnDeactivation error:nil];
            [Tools showToast:@"无法播放，请检查本地文件"];
        }
    }
    [self refreshTrack];
}

- (void)pause {
    self.isInterruption = NO;
    if (!self.isPlaying) return;
    [self.player pause];
    self.isPlaying = NO;
    [self refreshTrack];
}

- (void)playOrPause {
    if (self.isPlaying) [self pause];
    else [self resume];
}

- (void)refreshTrack {
    MusicModel *music = [MusicManager getMusicWithId:self.playingMusic];
    if (self.isViewLoaded) {
        NSString *title = music.name ?: @"暂无歌曲";
        self.title = music.singer.length ? [NSString stringWithFormat:@"%@ - %@", title, music.singer] : title;
        self.playBtn.selected = self.isPlaying;
        self.playBtn.accessibilityLabel = self.isPlaying ? @"暂停" : @"播放";
        self.likeBtn.enabled = self.playBtn.enabled = music != nil;
        self.likeBtn.selected = [MusicManager musicIsLike:self.playingMusic];
        self.likeBtn.accessibilityLabel = self.likeBtn.selected ? @"取消收藏" : @"收藏";
        self.totalTimeLabel.text = [self stringWithTime:self.player.duration];
        if (self.visible && ![(self.lrcView.fileName ?: @"") isEqualToString:(music.lrcname ?: @"")]) {
            self.lrcView.fileName = music.lrcname;
        }
    }
    [self refreshTimer];
    [self updateLockedScreenMusic];
    [NSNotificationCenter.defaultCenter postNotificationName:@"MusicChanged" object:self.playingMusic];
}

- (void)lyricsUpdated:(NSNotification *)notification {
    if (notification.object && ![self.playingMusic isEqual:notification.object]) return;
    if (self.isViewLoaded) self.lrcView.fileName = [MusicManager getMusicWithId:self.playingMusic].lrcname;
}

- (void)stopTimer {
    [self.timer invalidate];
    self.timer = nil;
}

- (void)refreshTimer {
    [self stopTimer];
    if (!self.visible || self.scrubbing || UIApplication.sharedApplication.applicationState == UIApplicationStateBackground) return;
    [self updateProgress];
    if (!self.isPlaying) return;
    self.timer = [NSTimer timerWithTimeInterval:0.2 target:self selector:@selector(updateProgress) userInfo:nil repeats:YES];
    self.timer.tolerance = 0.04;
    [NSRunLoop.mainRunLoop addTimer:self.timer forMode:NSRunLoopCommonModes];
}

- (void)updateProgress {
    NSTimeInterval time = self.player.currentTime;
    double duration = self.player.duration;
    CGFloat ratio = duration > 0 ? MIN(1, MAX(0, time / duration)) : 0;
    self.progressView.width = ratio * self.progressBg.width;
    self.slider.centerX = self.progressBg.x + self.progressView.width;
    self.progressLabel.text = [self stringWithTime:time];
    self.slider.accessibilityValue = self.progressLabel.text;
    self.lrcView.currentTime = time;
}

- (NSString *)stringWithTime:(NSTimeInterval)time {
    NSInteger seconds = isfinite(time) ? MAX(0, (NSInteger)time) : 0;
    return [NSString stringWithFormat:@"%02ld:%02ld", (long)(seconds / 60), (long)(seconds % 60)];
}

- (void)panSlider:(UIPanGestureRecognizer *)sender {
    if (!self.player || self.progressBg.width <= 0) return;
    if (sender.state == UIGestureRecognizerStateBegan) {
        self.scrubbing = YES;
        [self stopTimer];
    }
    CGFloat x = [sender locationInView:self.progressBg].x;
    CGFloat width = MIN(self.progressBg.width, MAX(0, x));
    NSTimeInterval time = self.player.duration * width / self.progressBg.width;
    self.slider.centerX = self.progressBg.x + width;
    self.progressView.width = width;
    self.progressLabel.text = [self stringWithTime:time];
    if (sender.state == UIGestureRecognizerStateEnded || sender.state == UIGestureRecognizerStateCancelled ||
        sender.state == UIGestureRecognizerStateFailed) {
        self.scrubbing = NO;
        if (sender.state == UIGestureRecognizerStateEnded) [self seekToTime:time];
        [self refreshTimer];
    }
}

- (void)tapProgressView:(UITapGestureRecognizer *)sender {
    if (sender.view.width > 0) [self seekToTime:[sender locationInView:sender.view].x / sender.view.width * self.player.duration];
}

- (void)seekToTime:(double)time {
    if (![self canSeek] || !isfinite(time)) return;
    self.player.currentTime = MIN(self.player.duration, MAX(0, time));
    if (self.visible) [self updateProgress];
    [self updateLockedScreenMusic];
}

- (void)likeBtnAction:(UIButton *)sender {
    if (sender.selected) [MusicManager cancelLikeMusic:self.playingMusic];
    else [MusicManager likeMusic:self.playingMusic];
    sender.accessibilityLabel = sender.selected ? @"取消收藏" : @"收藏";
}

- (void)updateModeButton {
    NSArray *icons = @[@"play_circle", @"play_random", @"play_single"];
    _modeBtn.accessibilityLabel = @[@"列表循环", @"随机播放", @"单曲循环"][self.mode];
    [_modeBtn setImage:ImageWithName(icons[self.mode]) forState:UIControlStateNormal];
}

- (void)resetShuffle {
    self.randomMusicIds = self.mode == 1 ? [MusicManager shuffledIDs:self.musicIds] : nil;
}

- (void)modeBtnAction:(UIButton *)sender {
    self.mode = (self.mode + 1) % 3;
    [CacheManager setInt:self.mode forKey:@"PlayMode"];
    [self resetShuffle];
    [self updateModeButton];
    [Tools showToast:sender.accessibilityLabel];
}

+ (NSString *)trackInQueue:(NSArray *)queue relativeTo:(NSString *)current offset:(NSInteger)offset {
    NSUInteger count = queue.count;
    if (!count) return nil;
    NSUInteger index = current ? [queue indexOfObject:current] : NSNotFound;
    if (index == NSNotFound) return offset < 0 ? queue.lastObject : queue.firstObject;
    return queue[(index + (offset < 0 ? count - 1 : 1)) % count];
}

- (void)advance:(NSInteger)offset {
    NSArray *queue = self.mode == 1 ? self.randomMusicIds : self.musicIds;
    NSString *track = offset ? [PlayerVC trackInQueue:queue relativeTo:self.playingMusic offset:offset] : self.playingMusic;
    if (!track) {
        [self pause];
        return;
    }
    if (![MusicManager getMusicWithId:track]) {
        [self pause];
        [Tools showToast:@"下一首歌曲信息已失效"];
        return;
    }
    [self clearPlayer];
    self.playingMusic = track;
    [self persistQueue];
    [self resume];
}

- (void)previous { [self advance:-1]; }
- (void)next { [self advance:1]; }

- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag {
    if (player != self.player) return;
    BOOL sleep = self.sleepDeadline && self.sleepDeadline.timeIntervalSinceNow <= 0;
    if (sleep) {
        self.sleepDeadline = nil;
        [NSNotificationCenter.defaultCenter postNotificationName:@"SleepTimerEnded" object:nil];
    }
    if (sleep || !flag || !self.musicIds.count) {
        player.currentTime = 0;
        [self pause];
        [AVAudioSession.sharedInstance setActive:NO withOptions:AVAudioSessionSetActiveOptionNotifyOthersOnDeactivation error:nil];
        return;
    }
    [self advance:(self.mode == 2 && [self.musicIds containsObject:self.playingMusic]) ? 0 : 1];
}

- (void)audioPlayerDecodeErrorDidOccur:(AVAudioPlayer *)player error:(NSError *)error {
    if (player != self.player) return;
    [self clearPlayer];
    [self refreshTrack];
    [Tools showToast:@"音频解码失败"];
}

- (void)updateLockedScreenMusic {
    MPRemoteCommandCenter.sharedCommandCenter.changePlaybackPositionCommand.enabled = [self canSeek];
    MPNowPlayingInfoCenter *center = MPNowPlayingInfoCenter.defaultCenter;
    if (!self.player) {
        if (center.nowPlayingInfo) center.nowPlayingInfo = nil;
        return;
    }
    NSString *musicID = self.playingMusic;
    MusicModel *music = [MusicManager getMusicWithId:musicID];
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    info[MPMediaItemPropertyTitle] = music.name;
    info[MPMediaItemPropertyArtist] = music.singer;
    info[MPMediaItemPropertyPlaybackDuration] = @(self.player.duration);
    info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = @(self.player.currentTime);
    info[MPNowPlayingInfoPropertyPlaybackRate] = @(self.isPlaying ? 1.0 : 0.0);
    info[MPMediaItemPropertyArtwork] = self.artwork;
    center.nowPlayingInfo = info;
    if (self.artwork) return;
    kWeakself;
    [MusicManager loadCoverForID:musicID completion:^(UIImage *image) {
        if (!image || !weakSelf.player || ![weakSelf.playingMusic isEqualToString:musicID]) return;
        weakSelf.artwork = [[MPMediaItemArtwork alloc] initWithBoundsSize:image.size requestHandler:^UIImage *(CGSize size) {
            return image;
        }];
        NSMutableDictionary *current = [center.nowPlayingInfo mutableCopy];
        current[MPMediaItemPropertyArtwork] = weakSelf.artwork;
        center.nowPlayingInfo = current;
    }];
}

@end
