//
//  HomeVC.m
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "HomeVC.h"
#import "MusicModel.h"
#import "MusicListCell.h"
#import "PlayerVC.h"
#import "HeaderView.h"

@interface HomeVC ()<UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate, UITextFieldDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UIView *searchView;
@property (nonatomic, strong) UIView *topView;
@property (nonatomic, strong) HeaderView *header;
@property (nonatomic, copy) NSArray *musicList;
@property (nonatomic, copy) NSArray *playList;
@property (nonatomic, strong) UIButton *calcelBtn;
@property (nonatomic, strong) UITextField *textView;
@end

@implementation HomeVC

- (void)loadView {
    [super loadView];
    [self loadData];
    [self loadUI];
}

- (void)loadData {
    self.musicList = [MusicManager getAllMusicIds];
    self.playList = self.musicList;
}

- (void)viewDidAppear:(BOOL)animated {
    [MusicManager shareMusic];
}

- (void)loadUI {
    self.contentView.scrollEnabled = NO;
    self.contentView.backgroundColor = UIColor.whiteColor;
    [self.contentView addSubview:self.tableView];
    [self.contentView addSubview:self.topView];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicChanged:) name:@"MusicChanged" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicListUpdate:) name:@"MusicListUpdate" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(likeListUpdate:) name:@"LikeListUpdate" object:nil];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, self.topView.height, ScreenWidth, self.contentView.height - self.topView.height) style:UITableViewStyleGrouped];
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorColor = ClearColor;
        _tableView.rowHeight = 70;
        _tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0.1)];
    }
    return _tableView;
}

- (UIView *)topView {
    if (!_topView) {
        _topView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, NavigationBarHeight + 20)];
        [_topView addSubview:self.header];
        [_topView addSubview:self.searchView];
        CAGradientLayer *gradient = [CAGradientLayer layer];
        gradient.frame = _topView.bounds;
        gradient.colors = @[(id)COLORA(0, 153, 255, 0.2).CGColor, (id)COLORA(0, 153, 255, 0.01).CGColor];
        gradient.startPoint = CGPointMake(0, 0);
        gradient.endPoint = CGPointMake(0, 1);
        [_topView.layer insertSublayer:gradient atIndex:0];
    }
    return _topView;
}

- (HeaderView *)header {
    if (!_header) {
        _header = [[HeaderView alloc] initWithFrame:CGRectMake(LeftMargin, StatusBarHeight, 50, 50)];
    }
    return _header;
}

- (UIView *)searchView {
    if (!_searchView) {
        _searchView = [[UIView alloc] initWithFrame:CGRectMake(self.header.right + LeftMargin, StatusBarHeight + 7, ScreenWidth - self.header.right - 2*LeftMargin, 40)];
        _searchView.backgroundColor = UIColor.whiteColor;
        [_searchView showRadius:20];
        
        UIButton *searchIcon = [UIButton buttonWithType:UIButtonTypeCustom];
        searchIcon.frame = CGRectMake(0, 0, 40, 40);
        [searchIcon setImage:ImageWithName(@"ic_chatgroup_search") forState:UIControlStateNormal];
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
        _calcelBtn.hidden = YES;
        [_searchView addSubview:_calcelBtn];
    }
    return _searchView;
}

- (void)calcelBtnClick {
    [self.view endEditing:YES];
    self.textView.text = @"";
    [self search:nil];
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
   NSString *newString = [textField.text stringByReplacingCharactersInRange:range withString:string];
    if (newString.length > 100) {
        textField.text = [newString substringToIndex:100];
        return NO;
    }
    [self search:newString];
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
        self.playList = self.musicList;
        [self.tableView reloadData];
        self.calcelBtn.hidden = YES;
        return;
    }
    self.calcelBtn.hidden = NO;
    NSMutableArray *searchIds = [NSMutableArray array];
    NSArray *musics = [MusicManager getAllMusics];
    for (MusicModel *music in musics) {
        NSRange nameRange = [music.name rangeOfString:string];
        BOOL include = NO;
        if (nameRange.length > 0) {
            include = YES;
        }
        NSRange singerRange = [music.singer rangeOfString:string];
        if (singerRange.length > 0) {
            include = YES;
        }
        if (include) {
            [searchIds addObject:music.idStr];
        }
    }
    self.playList = [searchIds copy];
    [self.tableView reloadData];
}

- (UIContextMenuConfiguration *)tableView:(UITableView *)tableView contextMenuConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point  API_AVAILABLE(ios(13.0)){
    UIContextMenuConfiguration *configuration = [UIContextMenuConfiguration configurationWithIdentifier:nil previewProvider:nil actionProvider:^UIMenu * _Nullable(NSArray<UIMenuElement *> * _Nonnull suggestedActions) {
        UIAction *edit = [UIAction actionWithTitle:@"编辑" image:nil identifier:nil handler:^(UIAction * _Nonnull action) {
            [MusicManager editMusic:self.playList[indexPath.row]];
        }];
        UIAction *addTo = [UIAction actionWithTitle:@"添加到歌单" image:nil identifier:nil handler:^(UIAction * _Nonnull action) {
            [self addMusicToSongList:self.playList[indexPath.row]];
        }];
        UIMenu *menu = [UIMenu menuWithTitle:@"" children:@[edit, addTo]];
        return menu;
    }];
    return configuration;
}

- (void)addMusicToSongList:(NSString *)musicId {
    NSArray *songList = [MusicManager getSongListNames];
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:@"添加到" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        NSLog(@"取消");
    }];
    [alertVC addAction:cancel];
    
    for (int i = 0; i < songList.count; i++) {
        NSString *name = songList[i];
        UIAlertAction *list = [UIAlertAction actionWithTitle:name style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [MusicManager addMusic:musicId toSongList:name];
        }];
        [alertVC addAction:list];
    }
    
    [VC presentViewController:alertVC animated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.playList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MusicListCell *cell = [MusicListCell musicCellWithTableView:tableView cellId:@"Home"];
    [cell loadMusic:self.playList[indexPath.row]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    PlayVC.musicIds = self.musicList;
    PlayVC.playingMusic = self.playList[indexPath.row];
    PlayVC.from = @"Home";
    [self.navigationController pushViewController:PlayVC animated:YES];
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tableView trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *musicId = self.playList[indexPath.row];
    UIContextualAction *delete = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"删除" handler:^(UIContextualAction * _Nonnull action, __kindof UIView * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
        [self deleteMusic:musicId];
    }];
    delete.backgroundColor = UIColor.redColor;
    BOOL isLike = [MusicManager musicIsLike:musicId];
    UIContextualAction *like = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:isLike ? @"取消收藏" : @"收藏" handler:^(UIContextualAction * _Nonnull action, __kindof UIView * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
        if (isLike) {
            [MusicManager cancelLikeMusic:musicId];
        }else {
            [MusicManager likeMusic:musicId];
        }
        [self.tableView reloadData];
    }];
    like.backgroundColor = isLike ? TextLightGrayColor : MainColor;
    UISwipeActionsConfiguration *config = [UISwipeActionsConfiguration configurationWithActions:@[delete, like]];
    return config;
}

- (void)deleteMusic:(NSString *)musicId {
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:nil message:@"是否从本地删除？" preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [self.tableView reloadData];
    }];
    UIAlertAction *sure = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [MusicManager deleteMusic:musicId];
        [self musicListUpdate:nil];
    }];
    [alertVC addAction:cancel];
    [alertVC addAction:sure];
    [VC presentViewController:alertVC animated:YES completion:nil];
}

- (void)musicChanged:(NSNotification *)noti {
    [self.tableView reloadData];
}

- (void)likeListUpdate:(NSNotification *)noti {
    [self.tableView reloadData];
}

- (void)musicListUpdate:(NSNotification *)noti {
    self.musicList = [MusicManager getAllMusicIds];
    self.playList = self.musicList;
    PlayVC.musicIds = self.musicList;
    [self.tableView reloadData];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
