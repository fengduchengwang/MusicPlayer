//
//  HomeVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "LrcView.h"
#import "LrcClient.h"
#import "LrcCell.h"
#import "NormalAlert.h"
#import "PlayerVC.h"

@interface LrcView () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, weak) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray *lrcLines;
@property (nonatomic, assign) NSInteger currentIndex;
@property (nonatomic, assign) NSUInteger loadGeneration;
@property (nonatomic, strong) NormalAlert *lrcAlert;
@property (nonatomic, strong) UIButton *addlrcBtn;
@property (nonatomic, strong) LrcClient *client;
@property (nonatomic, copy) NSString *searchID;
@property (nonatomic, copy) NSArray<LrcMatch *> *matches;
@property (nonatomic, weak) UISegmentedControl *sourcePicker;
@property (nonatomic, weak) UIScrollView *results;
@property (nonatomic, weak) UILabel *statusLabel;
@end

@implementation LrcView

- (void)setFileName:(NSString *)fileName {
    _fileName = [fileName copy];
    NSUInteger generation = ++self.loadGeneration;
    self.lrcLines = nil;
    self.currentIndex = NSNotFound;
    [self.tableView reloadData];
    [self.tableView setContentOffset:CGPointMake(0, -self.tableView.adjustedContentInset.top) animated:NO];
    [self cancelBtnClick];
    if (!fileName.length) return;
    kWeakself;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSMutableArray *lines = [LrcLine lrcLinesWithFileName:fileName];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakSelf.loadGeneration != generation) return;
            weakSelf.lrcLines = lines;
            [weakSelf.tableView reloadData];
            weakSelf.currentTime = weakSelf.currentTime;
        });
    });
}

- (void)setCurrentTime:(NSTimeInterval)time {
    _currentTime = time;
    NSInteger index = [LrcLine indexAtTime:time lines:self.lrcLines];
    if (index == self.currentIndex) return;
    NSInteger previous = self.currentIndex;
    self.currentIndex = index;
    if (previous != NSNotFound) {
        [self.tableView cellForRowAtIndexPath:[NSIndexPath indexPathForRow:previous inSection:0]].textLabel.font = FONT(13);
    }
    if (index == NSNotFound) {
        [self.tableView setContentOffset:CGPointMake(0, -self.tableView.adjustedContentInset.top) animated:NO];
        return;
    }
    NSIndexPath *path = [NSIndexPath indexPathForRow:index inSection:0];
    [self.tableView cellForRowAtIndexPath:path].textLabel.font = FONT_BOLD(16);
    if (!self.tableView.dragging && !self.tableView.decelerating) {
        [self.tableView scrollToRowAtIndexPath:path atScrollPosition:UITableViewScrollPositionMiddle
                                     animated:previous != NSNotFound && !UIAccessibilityIsReduceMotionEnabled()];
    }
}

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self commitInit];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)aDecoder {
    if (self = [super initWithCoder:aDecoder]) {
        [self commitInit];
    }
    return self;
}

- (void)commitInit {
    self.userInteractionEnabled = YES;
    UIImage *bgImage = [CacheManager objectForKey:@"LrcBgImage"];
    if (bgImage) {
        self.image = bgImage;
    }else {
        self.image = [Tools imageWithColor:COLOR(64, 113, 156)];
    }
    self.contentMode = UIViewContentModeScaleAspectFill;
    self.clipsToBounds = YES;
    UITableView *tableView = [[UITableView alloc] initWithFrame:self.bounds style:UITableViewStyleGrouped];
    tableView.delegate = self;
    tableView.dataSource = self;
    tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    tableView.backgroundColor = [UIColor clearColor];
    tableView.showsVerticalScrollIndicator = NO;
    tableView.rowHeight = UITableViewAutomaticDimension;
    tableView.estimatedRowHeight = 44;
    tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView = tableView;
    [self addSubview:tableView];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(lrcBgUpdate) name:@"LrcBgUpdateNotification" object:nil];
    self.client = [[LrcClient alloc] initWithSession:NSURLSession.sharedSession];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(trackChanged:) name:@"MusicChanged" object:nil];
    [self addSubview:self.addlrcBtn];
    
}

- (UIButton *)addlrcBtn {
    if (!_addlrcBtn) {
        _addlrcBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _addlrcBtn.titleLabel.font = FONT(12);
        _addlrcBtn.backgroundColor = COLORA(255, 255, 255, 0.2);
        _addlrcBtn.frame = CGRectMake(ScreenWidth - 92, 16, 76, 36);
        _addlrcBtn.accessibilityHint = @"轻点搜索，长按使用 QQ 音乐";
        [_addlrcBtn setTitle:@"搜歌词" forState:UIControlStateNormal];
        [_addlrcBtn addTarget:self action:@selector(searchLyrics) forControlEvents:UIControlEventTouchUpInside];
        [_addlrcBtn addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(lrcAction:)]];
        [_addlrcBtn showRadius:12];
        _addlrcBtn.layer.borderColor = UIColor.whiteColor.CGColor;
        _addlrcBtn.layer.borderWidth = 0.8;
    }
    return _addlrcBtn;
}

- (void)lrcAction:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) [self openSearch:LrcSourceQQ];
}

- (void)searchLyrics {
    [self openSearch:LrcSourceCloud];
}

- (void)trackChanged:(NSNotification *)note {
    if (self.searchID && ![self.searchID isEqualToString:PlayVC.playingMusic]) [self cancelBtnClick];
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (!self.window) [self cancelBtnClick];
}

- (void)cancelBtnClick {
    [self.client cancel];
    self.searchID = nil;
    self.matches = nil;
    [self.lrcAlert hide];
    self.lrcAlert = nil;
}

- (void)openSearch:(LrcSource)source {
    if (self.lrcAlert) return;
    NSString *musicID = PlayVC.playingMusic;
    MusicModel *music = [MusicManager getMusicWithId:musicID];
    NSString *title = [music.name stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!title.length) { [Tools showToast:@"请先选择有歌名的歌曲"]; return; }
    self.searchID = musicID;
    CGFloat width = MIN(420, ScreenWidth - 48);
    CGFloat height = MIN(456, ScreenHeight - 80);
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, height)];
    panel.backgroundColor = UIColor.systemBackgroundColor;
    [panel showRadius:20];
    UILabel *heading = [[UILabel alloc] initWithFrame:CGRectMake(18, 14, width - 36, 30)];
    heading.textAlignment = NSTextAlignmentCenter;
    heading.font = FONT_BOLD(17);
    heading.text = [NSString stringWithFormat:@"选择歌词 · %@", title];
    [panel addSubview:heading];

    UISegmentedControl *picker = [[UISegmentedControl alloc] initWithItems:@[@"网易云", @"QQ 音乐", @"LRCLIB"]];
    picker.frame = CGRectMake(16, 54, width - 32, 34);
    [picker addTarget:self action:@selector(sourceChanged:) forControlEvents:UIControlEventValueChanged];
    [panel addSubview:picker];
    self.sourcePicker = picker;

    UILabel *status = [[UILabel alloc] initWithFrame:CGRectMake(12, 88, width - 24, 38)];
    status.font = FONT(12);
    status.textColor = UIColor.secondaryLabelColor;
    status.textAlignment = NSTextAlignmentCenter;
    status.numberOfLines = 2;
    [panel addSubview:status];
    self.statusLabel = status;
    UIScrollView *results = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 126, width, height - 194)];
    [panel addSubview:results];
    self.results = results;

    UIButton *cancel = [UIButton buttonWithType:UIButtonTypeSystem];
    cancel.frame = CGRectMake(20, height - 58, width - 40, 44);
    cancel.backgroundColor = MainColor;
    cancel.titleLabel.font = FONT_BOLD(16);
    [cancel setTitle:@"取消" forState:UIControlStateNormal];
    [cancel setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [cancel addTarget:self action:@selector(cancelBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [cancel showRadius:14];
    [panel addSubview:cancel];

    self.lrcAlert = [[NormalAlert alloc] initWithCustomView:panel];
    [self.lrcAlert show];
    [self searchTitle:title source:source fallback:YES];
}

- (void)sourceChanged:(UISegmentedControl *)sender {
    MusicModel *music = [MusicManager getMusicWithId:self.searchID];
    if (!music.name.length) { [self cancelBtnClick]; return; }
    [self searchTitle:music.name source:sender.selectedSegmentIndex fallback:NO];
}

- (void)searchTitle:(NSString *)title source:(LrcSource)source fallback:(BOOL)fallback {
    self.sourcePicker.selectedSegmentIndex = source;
    self.statusLabel.text = @"正在搜索…";
    [self showMatches:@[]];
    kWeakself;
    [self.client search:title source:source completion:^(NSArray<LrcMatch *> *matches, NSError *error) {
        LrcView *view = weakSelf;
        if (!view.window || ![view.searchID isEqualToString:PlayVC.playingMusic]) return;
        if (error.code == NSURLErrorNotConnectedToInternet) {
            view.statusLabel.text = @"网络未连接，请联网后重试";
            return;
        }
        if (!matches.count && fallback && source != LrcSourceLibrary) {
            [view searchTitle:title source:LrcSourceLibrary fallback:NO];
            return;
        }
        if (error) {
            view.statusLabel.text = error.localizedDescription;
            return;
        }
        view.statusLabel.text = matches.count ? @"选择与当前歌曲匹配的版本" : @"未找到歌词，试试其他来源";
        NSString *artist = [MusicManager getMusicWithId:view.searchID].singer;
        NSInteger (^rank)(LrcMatch *) = ^NSInteger(LrcMatch *match) {
            NSInteger score = [match.title localizedCaseInsensitiveCompare:title] == NSOrderedSame ? 4 : 0;
            if (artist.length && [match.artist localizedStandardContainsString:artist]) score += 2;
            return score + (match.synced ? 1 : 0);
        };
        NSArray *ordered = [matches sortedArrayWithOptions:NSSortStable usingComparator:^NSComparisonResult(LrcMatch *a, LrcMatch *b) {
            return [@(rank(b)) compare:@(rank(a))];
        }];
        [view showMatches:ordered];
    }];
}

- (void)showMatches:(NSArray<LrcMatch *> *)matches {
    self.matches = matches;
    UIScrollView *scroll = self.results;
    for (UIView *child in scroll.subviews) if ([child isKindOfClass:UIButton.class]) [child removeFromSuperview];
    scroll.userInteractionEnabled = YES;
    scroll.contentOffset = CGPointZero;
    scroll.contentSize = CGSizeMake(scroll.width, matches.count * 54);
    for (NSUInteger i = 0; i < matches.count; i++) {
        LrcMatch *match = matches[i];
        UIButton *option = [UIButton buttonWithType:UIButtonTypeSystem];
        option.tag = i;
        option.frame = CGRectMake(18, i * 54, scroll.width - 36, 54);
        option.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        option.titleLabel.font = FONT(15);
        option.titleLabel.numberOfLines = 2;
        option.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        NSString *kind = match.source == LrcSourceLibrary ? (match.synced ? @" · 同步" : @" · 纯文本") : @"";
        NSString *artist = match.artist.length ? match.artist : @"未知歌手";
        NSString *label = [NSString stringWithFormat:@"%@\n%@%@", match.title, artist, kind];
        NSMutableAttributedString *attributed = [[NSMutableAttributedString alloc] initWithString:label
            attributes:@{NSFontAttributeName:FONT_BOLD(15), NSForegroundColorAttributeName:UIColor.labelColor}];
        [attributed addAttributes:@{NSFontAttributeName:FONT(13), NSForegroundColorAttributeName:UIColor.secondaryLabelColor}
                           range:NSMakeRange(match.title.length + 1, artist.length + kind.length)];
        [option setAttributedTitle:attributed forState:UIControlStateNormal];
        option.accessibilityLabel = label;
        [option addTarget:self action:@selector(selectMatch:) forControlEvents:UIControlEventTouchUpInside];
        [scroll addSubview:option];
    }
}

- (void)selectMatch:(UIButton *)button {
    if ((NSUInteger)button.tag >= self.matches.count || !self.results.userInteractionEnabled) return;
    NSString *target = self.searchID;
    if (![target isEqualToString:PlayVC.playingMusic]) { [self cancelBtnClick]; return; }
    self.results.userInteractionEnabled = NO;
    self.statusLabel.text = @"正在获取歌词…";
    kWeakself;
    [self.client fetchText:self.matches[button.tag] completion:^(NSString *text, NSError *error) {
        LrcView *view = weakSelf;
        if (!view.window || ![target isEqualToString:view.searchID] || ![target isEqualToString:PlayVC.playingMusic]) return;
        view.results.userInteractionEnabled = YES;
        if (error || !text.length || ![LrcLine parse:text].count) {
            view.statusLabel.text = error.localizedDescription ?: @"该版本暂无歌词，请选择其他版本";
            return;
        }
        if ([MusicManager addLrcContent:text ids:target]) [view cancelBtnClick];
        else view.statusLabel.text = @"保存失败，请重试";
    }];
}

- (void)lrcBgUpdate {
    UIImage *bgImage = [CacheManager objectForKey:@"LrcBgImage"];
    if (bgImage) {
        self.image = bgImage;
    }else {
        self.image = [Tools imageWithColor:COLOR(64, 113, 156)];
    }
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSString *message = self.fileName.length ? @"暂无可显示的歌词" : @"暂无歌词\n在「我的」点加号，选择「添加资源」导入 LRC 文件";
    [Tools setEmptyMessage:self.lrcLines.count ? nil : message table:tableView];
    if ([tableView.backgroundView isKindOfClass:UILabel.class]) ((UILabel *)tableView.backgroundView).textColor = UIColor.whiteColor;
    return self.lrcLines.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    LrcCell *cell = [LrcCell lrcCellWithTableView:tableView];
    cell.lrcLine = self.lrcLines[indexPath.row];
    
    if (indexPath.row == self.currentIndex) {
        
        cell.textLabel.font = [UIFont boldSystemFontOfSize:16];
    }
    else{
        cell.textLabel.font = [UIFont systemFontOfSize:13];
    }
    return cell;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.tableView.contentInset = UIEdgeInsetsMake(self.frame.size.height / 2, 0, self.frame.size.height / 2, 0);
}

@end
