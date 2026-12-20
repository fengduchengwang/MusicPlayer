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
#import "NormalAlert.h"

@interface PlayerVC () <AVAudioPlayerDelegate, UIGestureRecognizerDelegate>

/**
 *  播放器
 */
@property (nonatomic, strong) AVAudioPlayer *player;
/**
 *  下一首
 */
@property (nonatomic, copy) NSString *nextMusic;
/**
 *  显示播放进度条的定时器
 */
@property (nonatomic, strong) NSTimer *timer;
/**
 *  显示歌词的定时器
 */
@property (nonatomic, strong) CADisplayLink *lrcTimer;
/**
 *  判断歌曲播放过程中是否被电话等打断播放
 */
@property (nonatomic, assign) BOOL isInterruption;
/**
 *  歌词
 */
@property (nonatomic, strong) LrcView *lrcView;
@property (nonatomic, strong) NormalAlert *lrcAlert;
@property (nonatomic, strong) UIButton *addlrcBtn;
@property (nonatomic, strong) NSMutableArray *lrcList;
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
@property (nonatomic, copy) NSArray *singleMusicIds;

@end

@implementation PlayerVC

SINGLETON_M(PlayerVC)

- (void)viewDidLoad {
    [super viewDidLoad];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(AVAudioSessionInterruptionNotification:) name:AVAudioSessionInterruptionNotification object:nil];
}

- (void)AVAudioSessionInterruptionNotification: (NSNotification *)notificaiton {
    AVAudioSessionInterruptionType type = [notificaiton.userInfo[AVAudioSessionInterruptionTypeKey] intValue];
    if (type == AVAudioSessionInterruptionTypeBegan) {
        if (self.isPlaying) {
            [self playOrPause];
            self.isInterruption = YES;
        }
    } else {
        if (self.isInterruption) {
            self.isInterruption = NO;
            [self playOrPause];
        }
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self addCurrentTimer];
    [self addLrcTimer];
}

- (void)setPlayingMusic:(NSString *)playingMusic {
    if ([playingMusic isEqualToString:_playingMusic]) {
        return;
    }
    _playingMusic = playingMusic;
    [self startPlayingMusic];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self removeCurrentTimer];
    [self removeLrcTimer];
}

- (void)loadView {
    [super loadView];
    [self loadData];
    [self loadUI];
}

- (void)loadData {
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayback error:nil];
    [session setActive:YES error:nil];
}


- (void)viewDidAppear:(BOOL)animated{
    if([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.delegate = self;
    }
}

- (void)reqLrcList {
    MusicModel *music = [MusicManager getMusicWithId:self.playingMusic];
    NSString *path = StrFormat(@"https://c.y.qq.com/soso/fcgi-bin/music_search_new_platform?searchid=53806572956004615&t=1&aggr=1&cr=1&catZhida=1&lossless=0&flag_qc=0&p=1&n=20&w=%@", music.name);
    kWeakself;
    [Network getMusicListWithPath:path params:nil success:^(ResponseModel *responseDataModel) {
        weakSelf.lrcList = responseDataModel.dataArr;
        [weakSelf lrcSelectAlert];
    } failure:^(NSError *error) {
    }];
}

- (void)reqSongId:(NSString *)lrcId {
    if (lrcId.length == 0) {
        return;
    }
    NSString *path = StrFormat(@"https://c.y.qq.com/v8/fcg-bin/fcg_play_single_song.fcg?songid=%@&tpl=yqq_song_detail&format=jsonp&callback=getOneSongInfoCallback", lrcId);
    kWeakself;
    [Network getMidPath:path params:nil success:^(ResponseModel *responseDataModel) {
        NSArray *arr = responseDataModel.dataDic[@"data"];
        if (arr.count > 0) {
            NSDictionary *dic = arr[0];
            NSString *ids = dic[@"mid"];
            [weakSelf reqLrc:ids];
        }
    } failure:^(NSError *error) {
    }];
}

- (void)reqLrc:(NSString *)lrcId {
    if (lrcId.length == 0) {
        return;
    }
    NSString *path = StrFormat(@"https://c.y.qq.com/lyric/fcgi-bin/fcg_query_lyric_new.fcg?songmid=%@&format=json&nobase64=1", lrcId);
    kWeakself;
    [Network getLrcWithPath:path params:nil success:^(ResponseModel *responseDataModel) {
        NSString *lrcContent = responseDataModel.dataDic[@"lyric"];
        [MusicManager addLrcContent:lrcContent ids:weakSelf.playingMusic];
        MusicModel *model = [MusicManager getMusicWithId:weakSelf.playingMusic];
        weakSelf.lrcView.fileName = model.lrcname;
        [weakSelf cancelBtnClick];
    } failure:^(NSError *error) {
    }];
}

- (void)lrcSelectAlert {
    UIView *customView = [[UIView alloc] initWithFrame:CGRectMake(32, 0, ScreenWidth - 64, 360)];
    customView.backgroundColor = UIColor.whiteColor;
    [customView showRadius:20];
    
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 20, customView.width, 40)];
    title.textColor = TextBlackColor;
    title.font = FONT_BOLD(17);
    title.text = @"选择歌词";
    title.textAlignment = NSTextAlignmentCenter;
    [customView addSubview:title];
    
    UIScrollView *content = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 60, customView.width, 220)];
    content.contentSize = CGSizeMake(content.width, 44*_lrcList.count);
    [customView addSubview:content];
    
    for (int i = 0; i < _lrcList.count; i++) {
        NSDictionary *dic = _lrcList[i];
        UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        saveBtn.tag = i;
        saveBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        saveBtn.backgroundColor = UIColor.whiteColor;
        saveBtn.titleLabel.font = FONT(15);
        saveBtn.frame = CGRectMake(25, 44*i, customView.width - 30, 44);
        [saveBtn setTitle:StrFormat(@"%@-%@", NotNull(dic[@"fsong"]), NotNull(dic[@"fsinger"])) forState:UIControlStateNormal];
        [saveBtn setTitleColor:TextBlackColor forState:UIControlStateNormal];
        [saveBtn addTarget:self action:@selector(lrcSelect:) forControlEvents:UIControlEventTouchUpInside];
        [content addSubview:saveBtn];
    }
    
    UIButton *bottomBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    bottomBtn.backgroundColor = MainColor;
    bottomBtn.titleLabel.font = FONT(17);
    bottomBtn.frame = CGRectMake(50, 300, customView.width - 100, 44);
    [bottomBtn setTitle:@"取消" forState:UIControlStateNormal];
    [bottomBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [bottomBtn addTarget:self action:@selector(cancelBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [bottomBtn showRadius:bottomBtn.height/2];
    [customView addSubview:bottomBtn];
    
    [_lrcAlert hide];
    _lrcAlert = [[NormalAlert alloc] initWithCustomView:customView];
    [_lrcAlert show];
}

- (void)cancelBtnClick {
    [_lrcAlert hide];
}

- (void)lrcSelect:(UIButton *)sender {
    NSDictionary *dic = _lrcList[sender.tag];
    NSString *strf = dic[@"f"];
    NSArray *arr = [strf componentsSeparatedByString:@"|"];
    if (arr.count > 0) {
        NSString *ids = arr[0];
        [self reqSongId:ids];
    }
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer*)gestureRecognizer {
    return YES;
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
}

- (void)playWithMusic:(NSString *)musicId {
    MusicModel *music = [MusicManager getMusicWithId:musicId];
    NSURL *url = [NSURL fileURLWithPath:StrFormat(@"%@%@", App.musicPath, music.filename)];
    _player = nil;
    _player = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:nil];
    _player.delegate = self;
    [_player play];
    self.isPlaying = YES;
}

- (UIView *)topView {
    if (!_topView) {
        _topView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, self.contentView.height - 200 - SafeAreaBottomHeight)];
        _topView.backgroundColor = UIColor.whiteColor;
    }
    return _topView;
}

- (UIButton *)addlrcBtn {
    if (!_addlrcBtn) {
        _addlrcBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _addlrcBtn.titleLabel.font = FONT(12);
        _addlrcBtn.backgroundColor = COLORA(255, 255, 255, 0.2);
        _addlrcBtn.frame = CGRectMake(ScreenWidth - 80, 20, 60, 24);
        [_addlrcBtn setTitle:@"搜歌词" forState:UIControlStateNormal];
        [_addlrcBtn addTarget:self action:@selector(reqLrcList) forControlEvents:UIControlEventTouchUpInside];
        [_addlrcBtn showRadius:12];
        _addlrcBtn.layer.borderColor = UIColor.whiteColor.CGColor;
        _addlrcBtn.layer.borderWidth = 0.8;
    }
    return _addlrcBtn;
}

- (LrcView *)lrcView {
    if (!_lrcView) {
        _lrcView = [[LrcView alloc] initWithFrame:self.topView.bounds];
        [_lrcView addSubview:self.addlrcBtn];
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
        
        NSInteger playMode = [CacheManager intValueForKey:@"PlayMode"];
        if (playMode > 0) {
            _modeBtn.tag = playMode;
        }
        NSArray *arr = @[@"play_circle", @"play_random", @"play_single"];
        [_modeBtn setImage:ImageWithName(arr[_modeBtn.tag]) forState:UIControlStateNormal];
        if (_modeBtn.tag == 1) {
            self.randomMusicIds = [self randomItem:self.musicIds];
        }else if (_modeBtn.tag == 2) {
            self.randomMusicIds = @[self.playingMusic, self.playingMusic];
        }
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
        _slider = [[UIButton alloc] initWithFrame:CGRectMake(65, 30, 30, 30)];
        _slider.centerX = _progressBg.x;
        _slider.centerY = _progressBg.centerY;
        UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(11, 11, 8, 8)];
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
        
        UIView *clearView1 = [[UIView alloc] initWithFrame:CGRectMake(0, -30, ScreenWidth, 30)];
        [_bottomView addSubview:clearView1];
        CAGradientLayer *gradient1 = [CAGradientLayer layer];
        gradient1.frame = clearView1.bounds;
        gradient1.colors = @[(id)COLORA(255, 255, 255, 0).CGColor, (id)UIColor.whiteColor.CGColor];
        gradient1.startPoint = CGPointMake(0, 0);
        gradient1.endPoint = CGPointMake(0, 1);
        [clearView1.layer insertSublayer:gradient1 atIndex:0];
    }
    return _bottomView;
}

//开始播放音乐
- (void)startPlayingMusic {
    [self removeCurrentTimer];
    [self removeLrcTimer];
    MusicModel *model = [MusicManager getMusicWithId:self.playingMusic];
    NSString *title = NotNull(model.name);
    if (model.singer.length > 0) {
        title = [title stringByAppendingString:StrFormat(@"-%@", model.singer)];
    }
    self.title = title;
    self.progressLabel.text = @"00:00";
    //开发播放音乐
    [self playWithMusic:self.playingMusic];
    self.totalTimeLabel.text = [self stringWithTime:self.player.duration];
    //打开定时器
    [self addCurrentTimer];
    [self addLrcTimer];
    //切换歌词
    self.lrcView.fileName = model.lrcname;
    self.playBtn.selected = YES;
    
    //切换锁屏
    [self updateLockedScreenMusic];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"MusicChanged" object:nil];
}

/**
 *  添加定时器
 */
- (void)addCurrentTimer {
    self.likeBtn.selected = [MusicManager musicIsLike:self.playingMusic];
    if (![self.player isPlaying]) return;
    
    //在新增定时器之前，先移除之前的定时器
    [self removeCurrentTimer];
    [self updateCurrentTimer];
    self.timer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateCurrentTimer) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
}

/**
 *  移除定时器
 */
- (void)removeCurrentTimer
{
    [self.timer invalidate];
    self.timer = nil;
}

/**
 *  触发定时器
 */
- (void)updateCurrentTimer {
    double temp = self.player.currentTime / self.player.duration;
    self.slider.centerX = temp * self.progressBg.width + self.progressBg.x;
    self.progressView.width = self.slider.center.x - self.progressBg.x;
    self.progressLabel.text = [self stringWithTime:self.player.currentTime];
}


- (void)addLrcTimer {
    if (self.player.isPlaying == NO && self.lrcTimer) {
        [self updateLrcTimer];
        return;
    }
    [self removeLrcTimer];
    [self updateLrcTimer];
    self.lrcTimer = [CADisplayLink displayLinkWithTarget:self selector:@selector(updateLrcTimer)];
    [self.lrcTimer addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (void)removeLrcTimer
{
    [self.lrcTimer invalidate];
    self.lrcTimer = nil;
}

- (void)updateLrcTimer {
    self.lrcView.currentTime = self.player.currentTime;
}
/**
 *  将时间转化为合适的字符串
 *
 */
- (NSString *)stringWithTime:(NSTimeInterval)time
{
    int minute = time / 60;
    int second = (int)time % 60;
    return [NSString stringWithFormat:@"%02d:%02d",minute, second];
}
/**
 *  拖动滑块，要做的事情
 *
 */
- (void)panSlider:(UIPanGestureRecognizer *)sender {
    //得到挪动距离
    CGPoint point = [sender translationInView:sender.view];
    //将translation清空，免得重复叠加
    [sender setTranslation:CGPointZero inView:sender.view];
    
    sender.view.centerX += point.x;
    if (sender.view.centerX - self.progressBg.x < 0) {
        sender.view.centerX = self.progressBg.x;
    }else if (sender.view.centerX > self.progressBg.right){
        sender.view.x = self.progressBg.right;
    }
    self.progressView.width = sender.view.centerX - self.progressBg.x;
    CGFloat time = (self.progressView.width / self.progressBg.width) * self.player.duration;
    self.progressLabel.text = [self stringWithTime:time];
    
    if (sender.state == UIGestureRecognizerStateBegan) {
        [self removeCurrentTimer];
        [self removeLrcTimer];
    }
    else if (sender.state == UIGestureRecognizerStateEnded)
    {
        self.player.currentTime = time ;
        [self addCurrentTimer];
        [self addLrcTimer];
    }
}

/**
 *  轻击progressView，使得滑块走到对应位置
 *
 */
- (void)tapProgressView:(UITapGestureRecognizer *)sender {
    CGPoint point = [sender locationInView:sender.view];
    
    self.player.currentTime = (point.x / sender.view.width) * self.player.duration;
    
    [self updateCurrentTimer];
    [self updateLrcTimer];
}

- (void)likeBtnAction:(UIButton *)sender {
    sender.selected = !sender.selected;
    if (sender.selected) {
        [MusicManager likeMusic:self.playingMusic];
    }else {
        [MusicManager cancelLikeMusic:self.playingMusic];
    }
}

- (void)modeBtnAction:(id)sender {
    _modeBtn.tag ++;
    if (_modeBtn.tag >= 3) {
        _modeBtn.tag = 0;
    }
    NSArray *arr = @[@"play_circle", @"play_random", @"play_single"];
    NSString *image = arr[_modeBtn.tag % arr.count];
    [_modeBtn setImage:ImageWithName(image) forState:UIControlStateNormal];
    if (_modeBtn.tag == 1) {
        self.randomMusicIds = [self randomItem:self.musicIds];
    }else if (_modeBtn.tag == 2) {
        self.randomMusicIds = @[self.playingMusic, self.playingMusic];
    }
    [CacheManager setInt:_modeBtn.tag forKey:@"PlayMode"];
}

- (NSArray *)randomItem:(NSArray *)arr {
    NSArray *newArr = [arr sortedArrayUsingComparator:^NSComparisonResult(NSString *str1, NSString *str2) {
        int seed = arc4random_uniform(2);
        if (seed) {
            return [str1 compare:str2];
        } else {
            return [str2 compare:str1];
        }
    }];
    return newArr;
}

- (void)setMusicIds:(NSArray *)musicIds {
    _musicIds = musicIds;
    if (_modeBtn.tag == 1) {
        self.randomMusicIds = [self randomItem:self.musicIds];
    }else if (_modeBtn.tag == 2) {
        self.randomMusicIds = @[self.playingMusic, self.playingMusic];
    }
}
/**
 *  播放或者暂停
 *
 */
- (void)playOrPause {
    if (self.playBtn.isSelected == NO) {
        self.playBtn.selected = YES;
        [self.player play];
        self.isPlaying = YES;
        [self addCurrentTimer];
        [self addLrcTimer];
    }else {
        self.playBtn.selected = NO;
        if ([self.player isPlaying]) {
            [self.player pause];
            self.isPlaying = NO;
        }
        [self removeCurrentTimer];
        [self removeLrcTimer];
    }
}

- (void)previous {
    if (self.musicIds.count == 0) {
        return;
    }
    self.playingMusic = [self previousMusic];
    [self startPlayingMusic];
}

- (void)next {
    if (self.musicIds.count == 0) {
        return;
    }
    if (App.willStop) {//定时关闭
        App.willStop = NO;
        return;
    }
    self.playingMusic = [self nextMusic];
    [self startPlayingMusic];
}

- (NSString *)nextMusic {
    if (self.musicIds.count == 1) {
        return _playingMusic;
    }
    
    if (_modeBtn.tag == 1) {
        NSInteger nextIndex = 0;
        if ([self.randomMusicIds containsObject:_playingMusic]) {
            nextIndex = [self.randomMusicIds indexOfObject:_playingMusic] + 1;
            nextIndex = nextIndex % self.randomMusicIds.count;
        }
        return self.randomMusicIds[nextIndex];
    }else if (_modeBtn.tag == 2) {
        return self.playingMusic;
    }else {
        NSInteger nextIndex = 0;
        if ([self.musicIds containsObject:_playingMusic]) {
            nextIndex = [self.musicIds indexOfObject:_playingMusic] + 1;
            nextIndex = nextIndex % self.musicIds.count;
        }
        return self.musicIds[nextIndex];
    }
}

- (NSString *)previousMusic {
    if (self.musicIds.count == 1) {
        return _playingMusic;
    }
    NSInteger previousIndex = 0;
    if (_playingMusic) {
        previousIndex = [self.musicIds indexOfObject:_playingMusic] - 1;
        if (previousIndex < 0) {
            previousIndex = self.musicIds.count - 1;
        }
    }
    return self.musicIds[previousIndex];
}

#pragma mark ----AVAudioPlayerDelegate

- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag {
    [self next];
}

#pragma mark ----锁屏时候的设置，效果需要在真机上才可以看到
- (void)updateLockedScreenMusic {
    MPNowPlayingInfoCenter *center = [MPNowPlayingInfoCenter defaultCenter];
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    MusicModel *music = [MusicManager getMusicWithId:self.playingMusic];
    // 专辑名称
    info[MPMediaItemPropertyAlbumTitle] = music.name;
    // 歌手
    info[MPMediaItemPropertyArtist] = music.singer;
    // 歌曲名称
    info[MPMediaItemPropertyTitle] = music.name;
    // 设置图片
    info[MPMediaItemPropertyArtwork] = [[MPMediaItemArtwork alloc] initWithBoundsSize:CGSizeMake(100, 100) requestHandler:^UIImage *_Nonnull (CGSize size) {
        NSURL *url = [NSURL fileURLWithPath:StrFormat(@"%@%@", App.musicPath, music.filename)];
        AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url options:nil];
        NSArray * formatArray =  [asset availableMetadataFormats];
        NSString *format = formatArray.firstObject;
        NSArray *metaDataArray = [asset metadataForFormat:format];
        for (AVMutableMetadataItem *item in metaDataArray) {
            if ([item.commonKey isEqualToString:@"artwork"]) {//封面
                return [UIImage imageWithData:(NSData *)item.value];
            }
        }
        NSString *imageId = StrFormat(@"SingerName%@", music.singer);
        UIImage *image = [CacheManager objectForKey:imageId];
        if (image) {
            return image;
        }
        return [UIImage imageNamed:@"lrcbg.jpeg"];
    }];
    // 设置持续时间（歌曲的总时间）
    info[MPMediaItemPropertyPlaybackDuration] = @(self.player.duration);
    // 设置当前播放进度
    info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = @(self.player.currentTime);
    // 切换播放信息
    center.nowPlayingInfo = info;
    // 成为第一响应者（必备条件）
    [self becomeFirstResponder];
}

- (BOOL)willDealloc {
    return NO;
}

@end
