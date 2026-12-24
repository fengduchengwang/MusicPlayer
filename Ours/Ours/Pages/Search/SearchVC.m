//
//  SearchVC.m
//  Ours
//
//  Created by hao on 2023/4/20.
//

#import "SearchVC.h"
#import "SearchCell.h"
#import "PlayerVC.h"

#define DownloadSource @"DownloadSource"
#define Kuwo @"酷我"
#define Wyy @"网易云"

@interface SearchVC () <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UIView *searchView;
@property (nonatomic, copy) NSArray *playList;
@property (nonatomic, strong) UIButton *calcelBtn;
@property (nonatomic, strong) UITextField *textView;
@property (nonatomic, assign) BOOL isKuwo;
@property (nonatomic, strong) UISegmentedControl *sourcePicker;
@property (nonatomic, strong) NSURLSessionDataTask *searchTask;
@property (nonatomic, assign) NSUInteger queryGeneration;
@property (nonatomic, copy) NSString *emptyMessage;
@end

@implementation SearchVC

- (void)loadView {
    [super loadView];
    NSString *source = [CacheManager objectForKey:DownloadSource];
    _isKuwo = [source isEqual:Kuwo];
    self.emptyMessage = @"输入歌曲名或歌手名开始搜索";
    [self loadUI];
}

- (void)loadUI {
    self.contentView.scrollEnabled = NO;
    self.contentView.backgroundColor = UIColor.whiteColor;
    [self.contentView addSubview:self.searchView];
    self.sourcePicker = [[UISegmentedControl alloc] initWithItems:@[Wyy, Kuwo]];
    self.sourcePicker.selectedSegmentIndex = self.isKuwo ? 1 : 0;
    [self.sourcePicker addTarget:self action:@selector(changeSource) forControlEvents:UIControlEventValueChanged];
    [self.contentView addSubview:self.sourcePicker];
    [self.contentView addSubview:self.tableView];
    self.sourcePicker.translatesAutoresizingMaskIntoConstraints = NO;
    self.tableView.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [self.sourcePicker.topAnchor constraintEqualToAnchor:self.searchView.bottomAnchor constant:12],
        [self.sourcePicker.leadingAnchor constraintEqualToAnchor:self.searchView.leadingAnchor],
        [self.sourcePicker.trailingAnchor constraintEqualToAnchor:self.searchView.trailingAnchor],
        [self.tableView.topAnchor constraintEqualToAnchor:self.sourcePicker.bottomAnchor constant:8],
        [self.tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.tableView.bottomAnchor constraintEqualToAnchor:self.view.keyboardLayoutGuide.topAnchor]
    ]];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.textView becomeFirstResponder];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    if (self.isBeingDismissed || !self.presentingViewController) [self cancelSearch];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.contentView.frame = self.view.bounds;
    self.contentView.contentSize = self.contentView.bounds.size;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorColor = ClearColor;
        _tableView.rowHeight = 70;
        _tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0.1)];
    }
    return _tableView;
}

- (UIView *)searchView {
    if (!_searchView) {
        _searchView = [[UIView alloc] initWithFrame:CGRectMake(LeftMargin, 20, SafeWidth, 40)];
        _searchView.backgroundColor = BGColor;
        _searchView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        [_searchView showRadius:20];
        
        UIButton *searchIcon = [UIButton buttonWithType:UIButtonTypeCustom];
        searchIcon.frame = CGRectMake(0, 0, 40, 40);
        [searchIcon setImage:ImageWithName(@"ic_chatgroup_search") forState:UIControlStateNormal];
        [searchIcon addTarget:self action:@selector(submitSearch) forControlEvents:UIControlEventTouchUpInside];
        [_searchView addSubview:searchIcon];
        
        _textView = [[UITextField alloc] initWithFrame:CGRectMake(searchIcon.right, 0, _searchView.width - searchIcon.right - 60, _searchView.height)];
        _textView.keyboardType = UIKeyboardTypeDefault;
        _textView.returnKeyType = UIReturnKeySearch;
        _textView.inputAccessoryView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0)];
        _textView.delegate = self;
        [_textView addTarget:self action:@selector(textChanged:) forControlEvents:UIControlEventEditingChanged];
        searchIcon.accessibilityLabel = @"搜索";
        _textView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        _textView.placeholder = @"搜索歌曲或歌手";
        _textView.font = FONT(15);
        _textView.textColor = TextBlackColor;
        _textView.textAlignment = NSTextAlignmentLeft;
        _textView.clearButtonMode = UITextFieldViewModeWhileEditing;
        [_searchView addSubview:_textView];
        
        _calcelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _calcelBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
        _calcelBtn.titleLabel.font = FONT(15);
        _calcelBtn.frame = CGRectMake(_textView.right, 0, 60, 40);
        [_calcelBtn setTitleColor:MainColor forState:UIControlStateNormal];
        [_calcelBtn setTitle:@"取消" forState:UIControlStateNormal];
        [_calcelBtn addTarget:self action:@selector(calcelBtnClick) forControlEvents:UIControlEventTouchUpInside];
        [_searchView addSubview:_calcelBtn];
    }
    return _searchView;
}

- (void)changeSource {
    self.isKuwo = self.sourcePicker.selectedSegmentIndex == 1;
    [CacheManager saveObject:self.isKuwo ? Kuwo : Wyy forKey:DownloadSource];
    [self updateSearchImmediately:YES allowFallback:NO];
}

- (void)cancelSearch {
    self.queryGeneration++;
    [self.searchTask cancel];
    self.searchTask = nil;
}

- (void)calcelBtnClick {
    [self cancelSearch];
    [self.view endEditing:YES];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)textChanged:(UITextField *)field {
    [self updateSearchImmediately:NO allowFallback:YES];
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self.view endEditing:YES];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self submitSearch];
    return YES;
}

- (void)submitSearch {
    [self.textView unmarkText];
    [self.view endEditing:YES];
    if (!self.searchTask && !self.playList.count) [self updateSearchImmediately:YES allowFallback:YES];
}

- (void)updateSearchImmediately:(BOOL)immediate allowFallback:(BOOL)fallback {
    [self cancelSearch];
    NSUInteger generation = self.queryGeneration;
    NSString *query = [self.textView.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    BOOL ready = query.length && !self.textView.markedTextRange;
    self.playList = @[];
    self.emptyMessage = ready ? @"正在搜索…" : @"输入歌曲名或歌手名开始搜索";
    [self.tableView reloadData];
    if (!ready) return;
    if (immediate) {
        [self search:query allowFallback:fallback];
        return;
    }
    kWeakself;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 400 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        if (weakSelf.queryGeneration == generation && weakSelf.viewIfLoaded.window) {
            [weakSelf search:query allowFallback:fallback];
        }
    });
}

- (void)search:(NSString *)query allowFallback:(BOOL)fallback {
    NSUInteger generation = self.queryGeneration;
    BOOL kuwo = self.isKuwo;
    kWeakself;
    self.searchTask = [Network searchSongs:query kuwo:kuwo success:^(ResponseModel *response) {
        if (weakSelf.queryGeneration != generation) return;
        weakSelf.searchTask = nil;
        weakSelf.playList = response.dataArr;
        weakSelf.emptyMessage = response.dataArr.count ? nil : @"没有找到匹配的歌曲";
        [weakSelf.tableView reloadData];
    } failure:^(NSError *error) {
        SearchVC *page = weakSelf;
        if (!page || page.queryGeneration != generation || error.code == NSURLErrorCancelled) return;
        page.searchTask = nil;
        if (error.code == NSURLErrorNotConnectedToInternet) {
            page.emptyMessage = @"网络未连接，请联网后重试";
        } else if (fallback) {
            // 仅本次搜索切换一次。用户主动选择的来源仍保留在本地。
            page.isKuwo = !kuwo;
            page.sourcePicker.selectedSegmentIndex = page.isKuwo ? 1 : 0;
            page.emptyMessage = [NSString stringWithFormat:@"正在切换到%@…", page.isKuwo ? Kuwo : Wyy];
            [page.tableView reloadData];
            [page search:query allowFallback:NO];
            return;
        } else if (error.code == 429) {
            page.emptyMessage = @"当前来源请求频繁，请稍后重试或切换来源";
        } else {
            page.emptyMessage = @"搜索失败，请检查网络或切换来源";
        }
        [page.tableView reloadData];
    }];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    [Tools setEmptyMessage:self.playList.count ? nil : self.emptyMessage table:tableView];
    return self.playList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    SearchCell *cell = [SearchCell musicCellWithTableView:tableView cellId:@"Search"];
    if (_isKuwo) {
        [cell loadDogMusic:self.playList[indexPath.row] index:indexPath.row];
    }else {
        [cell loadMusic:self.playList[indexPath.row] index:indexPath.row];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.playList.count) return;
    NSDictionary *dic = self.playList[indexPath.row];
    if (_isKuwo) {
        [self findDownloadUrl:dic];
    }else {
        [self downloadMusic:dic];
    }
}

- (void)downloadMusic:(NSDictionary *)dic {
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    info[@"name"] = NotNull(dic[@"name"]);
    NSArray *artists = dic[@"artists"];
    if ([artists isKindOfClass:NSArray.class] && [artists.firstObject isKindOfClass:NSDictionary.class]) {
        NSDictionary *artDic = artists[0];
        info[@"singer"] = NotNull(artDic[@"name"]);
    }
    NSString *path = StrFormat(@"http://music.163.com/song/media/outer/url?id=%@.mp3", dic[@"id"]);
    [Tools showHud:@"正在下载..."];
    [Network downloadWithPath:path success:^(ResponseModel *responseDataModel) {
        [Tools hideHud];
        [MusicManager copyMusic:responseDataModel.filePath info:info];
    } failure:^(NSError *error) {
        [Tools hideHud];
        [Tools showToast:@"该歌曲不支持下载"];
    } progress:^(CGFloat progress) {

    }];
}

- (void)findDownloadUrl:(NSDictionary *)dic {
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    NSString *name = dic[@"SONGNAME"];
    NSString *singer = dic[@"AARTIST"];
    NSString *ids = dic[@"MP3RID"];
    info[@"name"] = NotNull(name);
    info[@"singer"] = NotNull(singer);
    NSString *path = StrFormat(@"http://antiserver.kuwo.cn/anti.s?response=url&rid=%@&format=mp3&type=convert_url", ids);
    kWeakself;
    [Network dogSearchUrlPath:path params:nil success:^(ResponseModel *responseDataModel) {
        NSMutableDictionary *dicInfo = [NSMutableDictionary dictionaryWithDictionary:info];
        dicInfo[@"url"] = responseDataModel.dataStr;
        [weakSelf dogDownloadMusic:[dicInfo copy]];
    } failure:^(NSError *error) {
        [Tools showToast:@"请求失败，请稍后重试"];
    }];
}

- (void)dogDownloadMusic:(NSDictionary *)dic {
    NSString *path = dic[@"url"];
    if (![path isKindOfClass:NSString.class] || ![NSURL URLWithString:path].host.length) { [Tools showToast:@"链接不可用"]; return; }
    [Tools showHud:@"正在下载..."];
    [Network downloadWithPath:path success:^(ResponseModel *responseDataModel) {
        [Tools hideHud];
        [MusicManager copyMusic:responseDataModel.filePath info:[NSMutableDictionary dictionaryWithDictionary:dic]];
    } failure:^(NSError *error) {
        [Tools hideHud];
        [Tools showToast:@"该歌曲不支持下载"];
    } progress:^(CGFloat progress) {

    }];
}

@end

