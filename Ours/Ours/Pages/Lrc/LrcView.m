//
//  HomeVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "LrcView.h"
#import "LrcCell.h"
#import "NormalAlert.h"
#import "PlayerVC.h"
#import "HaoLabel.h"

@interface LrcView () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, weak) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray *lrcLines;
@property (nonatomic, assign) int currentIndex;
@property (nonatomic, strong) NormalAlert *lrcAlert;
@property (nonatomic, strong) UIButton *addlrcBtn;
@property (nonatomic, strong) NSMutableArray *lrcList;
@end

@implementation LrcView

- (NSMutableArray *)lrcLines {
    if (_lrcLines == nil) {
        _lrcLines = [LrcLine lrcLinesWithFileName:self.fileName];
    }
    return _lrcLines;
}

- (void)setFileName:(NSString *)fileName {
    _fileName = [fileName copy];
    [_lrcLines removeAllObjects];
    _lrcLines = nil;
    [self.tableView reloadData];
}

- (void)setCurrentTime:(NSTimeInterval)currentTime {
    if (_currentTime > currentTime) {
        self.currentIndex = 0;
    }
    _currentTime = currentTime;
    
    int minute = currentTime / 60;
    int second = (int)currentTime % 60;
    int msecond = (currentTime - (int)currentTime) * 100;
    NSString *currentTimeStr = [NSString stringWithFormat:@"%02d:%02d.%02d", minute, second, msecond];
    
    for (int i = self.currentIndex; i < self.lrcLines.count; i++) {
        LrcLine *currentLine = self.lrcLines[i];
        NSString *currentLineTime = currentLine.time;
        NSString *nextLineTime = nil;
        
        if (i + 1 < self.lrcLines.count) {
            LrcLine *nextLine = self.lrcLines[i + 1];
            nextLineTime = nextLine.time;
        }
        
        if (([currentTimeStr compare:currentLineTime] != NSOrderedAscending) && ([currentTimeStr compare:nextLineTime] == NSOrderedAscending) && (self.currentIndex != i)) {
            NSArray *reloadLines = @[[NSIndexPath indexPathForItem:self.currentIndex inSection:0],
                                     [NSIndexPath indexPathForItem:i inSection:0]];
            self.currentIndex = i;
            [self.tableView reloadData];
            [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForItem:self.currentIndex inSection:0] atScrollPosition:UITableViewScrollPositionTop animated:YES];
        }
        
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
        self.image = [Tools imageWithColor:COLORA(100, 200, 250, 0.4)];
    }
    self.contentMode = UIViewContentModeScaleToFill;
    self.clipsToBounds = YES;
    UITableView *tableView = [[UITableView alloc] initWithFrame:self.bounds style:UITableViewStyleGrouped];
    tableView.delegate = self;
    tableView.dataSource = self;
    tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    tableView.backgroundColor = [UIColor clearColor];
    tableView.showsVerticalScrollIndicator = NO;
    self.tableView = tableView;
    [self addSubview:tableView];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(lrcBgUpdate) name:@"LrcBgUpdateNotification" object:nil];
    [self addSubview:self.addlrcBtn];
    
    HaoLabel *label = [[HaoLabel alloc] initWithFrame:CGRectMake(LeftMargin, 300, SafeWidth, 100)];
    label.backgroundColor = UIColor.blackColor;
    label.font = FONT(35);
    label.text = @"测试";
    label.textAlignment = NSTextAlignmentCenter;
//    [self addSubview:label];
    
}

- (UIButton *)addlrcBtn {
    if (!_addlrcBtn) {
        _addlrcBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _addlrcBtn.titleLabel.font = FONT(12);
        _addlrcBtn.backgroundColor = COLORA(255, 255, 255, 0.2);
        _addlrcBtn.frame = CGRectMake(ScreenWidth - 80, 20, 60, 24);
        [_addlrcBtn setTitle:@"搜歌词" forState:UIControlStateNormal];
        [_addlrcBtn addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(reqLrcList2)]];
        [_addlrcBtn addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(lrcAction:)]];
        [_addlrcBtn showRadius:12];
        _addlrcBtn.layer.borderColor = UIColor.whiteColor.CGColor;
        _addlrcBtn.layer.borderWidth = 0.8;
    }
    return _addlrcBtn;
}

- (void)lrcAction:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [self reqLrcList];
    }
}

//qq歌曲列表
- (void)reqLrcList {
    MusicModel *music = [MusicManager getMusicWithId:PlayVC.playingMusic];
    NSString *path = StrFormat(@"https://c.y.qq.com/soso/fcgi-bin/music_search_new_platform?searchid=53806572956004615&t=1&aggr=1&cr=1&catZhida=1&lossless=0&flag_qc=0&p=1&n=20&w=%@", music.name);
    kWeakself;
    [Network getMusicListWithPath:path params:nil success:^(ResponseModel *responseDataModel) {
        weakSelf.lrcList = responseDataModel.dataArr;
        [weakSelf lrcSelectAlert];
    } failure:^(NSError *error) {
        [weakSelf reqLrcList2];
    }];
}

//网易云歌曲列表
- (void)reqLrcList2 {
    MusicModel *music = [MusicManager getMusicWithId:PlayVC.playingMusic];
    NSString *path = StrFormat(@"http://music.163.com/api/search/get/web?csrf_token=hlpretag=&hlposttag=&s=%@&type=1&offset=0&total=true&limit=20", music.name);
    kWeakself;
    [Network searchPath:path params:nil success:^(ResponseModel *responseDataModel) {
        weakSelf.lrcList = responseDataModel.dataArr;
        [weakSelf lrcSelectAlert2];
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
        [MusicManager addLrcContent:lrcContent ids:PlayVC.playingMusic];
        MusicModel *model = [MusicManager getMusicWithId:PlayVC.playingMusic];
        weakSelf.fileName = model.lrcname;
        [weakSelf cancelBtnClick];
    } failure:^(NSError *error) {
    }];
}

- (void)reqLrc2:(NSString *)lrcId {
    if (lrcId.length == 0) {
        return;
    }
    NSString *path = StrFormat(@"http://music.163.com/api/song/media?id=%@", lrcId);
    kWeakself;
    [Network getCloudLrcWithPath:path params:@{} success:^(ResponseModel *responseDataModel) {
        NSString *lrcContent = responseDataModel.dataDic[@"lyric"];
        [MusicManager addLrcContent:lrcContent ids:PlayVC.playingMusic];
        MusicModel *model = [MusicManager getMusicWithId:PlayVC.playingMusic];
        weakSelf.fileName = model.lrcname;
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

- (void)lrcSelectAlert2 {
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
        NSArray *arr = dic[@"artists"];
        NSString *singer = @"";
        if (arr.count > 0) {
            NSDictionary *artist = arr[0];
            singer = artist[@"name"];
        }
        [saveBtn setTitle:StrFormat(@"%@-%@", NotNull(dic[@"name"]), NotNull(singer)) forState:UIControlStateNormal];
        [saveBtn setTitleColor:TextBlackColor forState:UIControlStateNormal];
        [saveBtn addTarget:self action:@selector(lrcSelect2:) forControlEvents:UIControlEventTouchUpInside];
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

- (void)lrcSelect2:(UIButton *)sender {
    NSDictionary *dic = _lrcList[sender.tag];
    NSString *idString = [dic[@"id"] stringValue];
    [self reqLrc2:idString];
}


- (void)lrcBgUpdate {
    UIImage *bgImage = [CacheManager objectForKey:@"LrcBgImage"];
    if (bgImage) {
        self.image = bgImage;
    }else {
        self.image = [Tools imageWithColor:COLORA(100, 200, 250, 0.4)];
    }
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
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
