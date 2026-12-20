//
//  AVPlayerView.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "AVPlayerView.h"
#import <AVFoundation/AVFoundation.h>

@interface AVPlayerView ()
@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic, strong) AVPlayerItem *currentPlayerItem;
@property (nonatomic, strong) UIButton *bgBtn;
@property (nonatomic, strong) UIView *bottomView;
@property (nonatomic, strong) UIButton *playBtn;
@property (nonatomic, strong) UIButton *centerPlayBtn;
@property (nonatomic, strong) UISlider *progress;
@property (nonatomic, strong) UILabel *currentTime;
@property (nonatomic, strong) UILabel *totalTime;
@property (nonatomic, assign) BOOL isSliding;
@end


@implementation AVPlayerView

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback withOptions:AVAudioSessionCategoryOptionDefaultToSpeaker error:nil];
    }
    return self;
}

- (void)stopPlayback {
    [self removeNoti];
    [self pause];
    if (self.player) {
        [self.player replaceCurrentItemWithPlayerItem:nil];
    }
    self.currentPlayerItem = nil;
    self.player = nil;
    if (_playBtn) {
        _playBtn.selected = NO;
    }
    if (_centerPlayBtn) {
        _centerPlayBtn.selected = NO;
    }
    if (_bgBtn) {
        _bgBtn.selected = NO;
    }
    [self refreshPlayControls];
    if (_currentTime) {
        _currentTime.text = @"00:00";
    }
    if (_progress) {
        _progress.value = 0;
    }
    for (CALayer *layer in [self.layer.sublayers copy]) {
        if ([layer isKindOfClass:[AVPlayerLayer class]]) {
            [layer removeFromSuperlayer];
        }
    }
}

- (void)loadPlayer {
    [self removeNoti];
    [self stopPlayback];
    if (self.urlString.length > 0) {
        self.currentPlayerItem = [[AVPlayerItem alloc] initWithURL:URLEncode(self.urlString)];
    }else {
        self.currentPlayerItem = [[AVPlayerItem alloc] initWithURL:self.url];
    }
    self.player = [[AVPlayer alloc] initWithPlayerItem:self.currentPlayerItem];
    self.player.muted = self.isMuted;
    AVPlayerLayer *avLayer = [AVPlayerLayer playerLayerWithPlayer:self.player];
    avLayer.videoGravity = AVLayerVideoGravityResizeAspect;
    avLayer.frame = self.bounds;
    [self.layer addSublayer:avLayer];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playToEndTime:) name:AVPlayerItemDidPlayToEndTimeNotification object:self.currentPlayerItem];
    kWeakself;
    [self.player addPeriodicTimeObserverForInterval:CMTimeMake(1, 10.0) queue:dispatch_get_main_queue() usingBlock:^(CMTime time) {
        CGFloat currentPlayTime = (CGFloat)weakSelf.currentPlayerItem.currentTime.value/ weakSelf.currentPlayerItem.currentTime.timescale;
        [weakSelf updateSlider:currentPlayTime];
    }];
    if (!_bottomView) {
        [self createUI];
    }
    [self refreshPlayControls];
}

- (void)refreshPlayControls {
    BOOL playing = self.player && self.player.rate > 0.001;
    if (_playBtn) {
        _playBtn.selected = playing;
    }
    if (_centerPlayBtn) {
        _centerPlayBtn.selected = playing;
    }
}

- (void)createUI {
    [self addSubview:self.bgBtn];
    [self.bgBtn addSubview:self.centerPlayBtn];
    [self loadBottomView];
}

- (UIButton *)bgBtn {
    if (!_bgBtn) {
        _bgBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _bgBtn.frame = CGRectMake(0, 0, self.width, self.height);
        [_bgBtn addTarget:self action:@selector(bgClick:) forControlEvents:UIControlEventTouchUpInside];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction:)];
        tap.numberOfTapsRequired = 1;
        UITapGestureRecognizer *doubleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction:)];
        doubleTap.numberOfTapsRequired = 2;
        [self addGestureRecognizer:tap];
        [self addGestureRecognizer:doubleTap];
    }
    return _bgBtn;
}

- (void)setShowBottom:(BOOL)showBottom {
    _showBottom = showBottom;
    _bottomView.hidden = !showBottom;
}

- (UIButton *)centerPlayBtn {
    if (!_centerPlayBtn) {
        _centerPlayBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _centerPlayBtn.frame = CGRectMake(self.width/2 - 35, self.height/2 - 15, 70, 70);
        [_centerPlayBtn setImage:ImageWithName(@"ic_play_graybg") forState:UIControlStateNormal];
        [_centerPlayBtn setImage:nil forState:UIControlStateSelected];
        [_centerPlayBtn addTarget:self action:@selector(playAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _centerPlayBtn;
}

- (void)loadBottomView {
    _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, ScreenHeight - TabBarHeight - 40, ScreenWidth, 40)];
    _bottomView.hidden = !_showBottom;
    [self addSubview:_bottomView];
    
    _playBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _playBtn.frame = CGRectMake(30, 0, 40, 40);
    [_playBtn setImage:ImageWithName(@"ic_play_white") forState:UIControlStateNormal];
    [_playBtn setImage:ImageWithName(@"ic_play_status_normal") forState:UIControlStateSelected];
    [_playBtn addTarget:self action:@selector(playAction:) forControlEvents:UIControlEventTouchUpInside];
    [_bottomView addSubview:_playBtn];
    
    _currentTime = [[UILabel alloc] initWithFrame:CGRectMake(_playBtn.right - 10, 0, 60, 40)];
    _currentTime.textColor = UIColor.whiteColor;
    _currentTime.font = FONT(12);
    _currentTime.textAlignment = NSTextAlignmentRight;
    _currentTime.text = @"00:00";
    [_bottomView addSubview:_currentTime];
    
    _totalTime = [[UILabel alloc] initWithFrame:CGRectMake(ScreenWidth - 80, 0, 60, 40)];
    _totalTime.textColor = UIColor.whiteColor;
    _totalTime.font = FONT(12);
    _totalTime.textAlignment = NSTextAlignmentLeft;
    NSInteger time = (NSInteger)self.currentPlayerItem.asset.duration.value/self.currentPlayerItem.asset.duration.timescale;
    NSString *timeString = [Tools stringWithSecond:time];
    _totalTime.text = timeString;
    [_bottomView addSubview:_totalTime];
    
    _progress = [UISlider new];
    _progress.frame = CGRectMake(_currentTime.right + 5, 0, _totalTime.x - _currentTime.right - 10, 40);
    _progress.maximumTrackTintColor = COLORA(255, 255, 255, 0.3) ;
    _progress.minimumTrackTintColor = [UIColor whiteColor];
    [_progress addTarget:self action:@selector(sliderValueChanged:) forControlEvents:UIControlEventValueChanged];
    [_progress addTarget:self action:@selector(sliderEnded:) forControlEvents:UIControlEventTouchUpInside];
    [_bottomView addSubview:_progress];
}

- (void)updateSlider:(CGFloat)time {
    if (time > 0) {
        NSString *timeString = [Tools stringWithSecond:(NSInteger)time];
        _currentTime.text = timeString;
    }
    if (_isSliding) {
        return;
    }
    self.progress.value = time/CMTimeGetSeconds(self.player.currentItem.duration);
}

- (void)sliderValueChanged:(UISlider *)sender {
    NSLog(@"sliderValueChanged%@",@(sender.value));
    CMTime time = CMTimeMakeWithSeconds(sender.value*CMTimeGetSeconds(self.player.currentItem.duration), 1.0);
    [self.currentPlayerItem seekToTime:time completionHandler:nil];
    _isSliding = YES;
}

- (void)sliderEnded:(UISlider *)sender {
    NSLog(@"sliderEnded%@",@(sender.value));
    CMTime time = CMTimeMakeWithSeconds(sender.value*CMTimeGetSeconds(self.player.currentItem.duration), 1.0);
    [self.currentPlayerItem seekToTime:time completionHandler:nil];
    _isSliding = NO;
}

- (void)playToEndTime:(NSNotification *)noti {
    AVPlayerItem * playerItem = [noti object];
    [playerItem seekToTime:kCMTimeZero completionHandler:nil];
    [self pause];
    self.currentTime.text = @"00:00";
    [self refreshPlayControls];
}

- (void)play {
    [self.player play];
}

- (void)pause {
    [self.player pause];
}

- (void)playAction:(UIButton *)sender {
    if (self.player.rate < 0.001) {
        [self play];
    } else {
        [self pause];
    }
    [self refreshPlayControls];
}

- (void)tapAction:(id)sender {
    //屏蔽单击双击
}

- (void)bgClick:(UIButton *)sender {
    sender.selected = !sender.selected;
    if (sender.selected) {
        [self hideBottomView];
    }else {
        [self showBottomView];
    }
}

- (void)showBottomView {
    [UIView animateWithDuration:0.3 animations:^{
        self.bottomView.alpha = 1;
    } completion:^(BOOL finished) {
        
    }];
}

- (void)hideBottomView {
    [UIView animateWithDuration:0.3 animations:^{
        self.bottomView.alpha = 0;
    } completion:^(BOOL finished) {
        
    }];
}

- (void)removeNoti {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)setIsMuted:(BOOL)isMuted {
    _isMuted = isMuted;
    self.player.muted = _isMuted;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [_bottomView removeFromSuperview];
}

@end
