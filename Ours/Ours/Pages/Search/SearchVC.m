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
@end

@implementation SearchVC

- (void)loadView {
    [super loadView];
    NSString *source = [CacheManager objectForKey:DownloadSource];
    _isKuwo = [source isEqualToString:Kuwo];
    [self loadUI];
}

- (void)loadUI {
    self.contentView.scrollEnabled = NO;
    self.contentView.backgroundColor = UIColor.whiteColor;
    [self.contentView addSubview:self.searchView];
    [self.contentView addSubview:self.tableView];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [_textView becomeFirstResponder];
}

- (void)viewDidLoad {
    [super viewDidLoad];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, NavigationBarHeight + 20, ScreenWidth, self.contentView.height - NavigationBarHeight - 20) style:UITableViewStyleGrouped];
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
        [_searchView showRadius:20];
        
        UIButton *searchIcon = [UIButton buttonWithType:UIButtonTypeCustom];
        searchIcon.frame = CGRectMake(0, 0, 40, 40);
        [searchIcon setImage:ImageWithName(@"ic_chatgroup_search") forState:UIControlStateNormal];
        [searchIcon addTarget:self action:@selector(changeSource) forControlEvents:UIControlEventTouchUpInside];
        [_searchView addSubview:searchIcon];
        
        _textView = [[UITextField alloc] initWithFrame:CGRectMake(searchIcon.right, 0, _searchView.width - searchIcon.right - 60, _searchView.height)];
        _textView.keyboardType = UIKeyboardTypeDefault;
        _textView.returnKeyType = UIReturnKeySearch;
        _textView.inputAccessoryView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0)];
        _textView.delegate = self;
        _textView.placeholder = @"搜索";
        _textView.font = FONT(15);
        _textView.textColor = TextBlackColor;
        _textView.textAlignment = NSTextAlignmentLeft;
        _textView.clearButtonMode = UITextFieldViewModeNever;
        [_searchView addSubview:_textView];
        
        _calcelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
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
    NSString *source = [CacheManager objectForKey:DownloadSource];
    if (!source) {
        source = Wyy;
    }
    NSString *now = StrFormat(@"当前下载源：%@", source);
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:now message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
    }];
    UIAlertAction *wyy = [UIAlertAction actionWithTitle:Wyy style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [CacheManager saveObject:Wyy forKey:DownloadSource];
        [Tools showToast:StrFormat(@"已切换为：%@", Wyy)];
        self.isKuwo = NO;
        self.textView.text = @"";
        self.playList = @[];
        [self.tableView reloadData];
    }];
    UIAlertAction *kuwo = [UIAlertAction actionWithTitle:Kuwo style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [CacheManager saveObject:Kuwo forKey:DownloadSource];
        [Tools showToast:StrFormat(@"已切换为：%@", Kuwo)];
        self.isKuwo = YES;
        self.textView.text = @"";
        self.playList = @[];
        [self.tableView reloadData];
    }];
    
    [alertVC addAction:cancel];
    [alertVC addAction:wyy];
    [alertVC addAction:kuwo];
    [self presentViewController:alertVC animated:YES completion:nil];
}

- (void)calcelBtnClick {
    [self.view endEditing:YES];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
   NSString *newString = [textField.text stringByReplacingCharactersInRange:range withString:string];
    if (newString.length > 100) {
        textField.text = [newString substringToIndex:100];
        return NO;
    }
    if (_isKuwo) {
        [self dogSearch:newString];
    }else {
        [self search:newString];
    }
    return YES;
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self.view endEditing:YES];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self.view endEditing:YES];
    return YES;
}

- (void)search:(NSString *)string {
    if (string.length == 0) {
        self.playList = @[];
        [self.tableView reloadData];
        return;
    }
    NSString *path = StrFormat(@"http://music.163.com/api/search/get/web?csrf_token=hlpretag=&hlposttag=&s=%@&type=1&offset=0&total=true&limit=20", string);
    kWeakself;
    [Network searchPath:path params:nil success:^(ResponseModel *responseDataModel) {
        weakSelf.playList = responseDataModel.dataArr;
        [weakSelf.tableView reloadData];
    } failure:^(NSError *error) {
    }];
}

- (void)dogSearch:(NSString *)string {
    if (string.length == 0) {
        self.playList = @[];
        [self.tableView reloadData];
        return;
    }
    NSString *path = StrFormat(@"http://search.kuwo.cn/r.s?SONGNAME=%@&ft=music&rformat=json&encoding=utf8&rn=8&callback=song&vipver=MUSIC_8.0.3.1", string);
    kWeakself;
    [Network dogSearchPath:path params:nil success:^(ResponseModel *responseDataModel) {
        weakSelf.playList = responseDataModel.dataArr;
        [weakSelf.tableView reloadData];
    } failure:^(NSError *error) {
    }];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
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
    if (artists.count > 0) {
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
        NSLog(@"success%lf", progress);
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
    }];
}

- (void)dogDownloadMusic:(NSDictionary *)dic {
    NSString *path = dic[@"url"];
    [Tools showHud:@"正在下载..."];
    [Network downloadWithPath:path success:^(ResponseModel *responseDataModel) {
        [Tools hideHud];
        [MusicManager copyMusic:responseDataModel.filePath info:[NSMutableDictionary dictionaryWithDictionary:dic]];
    } failure:^(NSError *error) {
        [Tools hideHud];
        [Tools showToast:@"该歌曲不支持下载"];
    } progress:^(CGFloat progress) {
        NSLog(@"success%lf", progress);
    }];
}

@end

