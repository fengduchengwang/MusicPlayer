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
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import "EditSongListAlert.h"

@interface HomeVC ()<UIDocumentPickerDelegate, UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate, UITextFieldDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UIView *searchView;
@property (nonatomic, strong) UIView *topView;
@property (nonatomic, strong) HeaderView *header;
@property (nonatomic, copy) NSArray *musicList;
@property (nonatomic, strong) NSOperation *searchTask;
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
    [super viewDidAppear:animated];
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
        _tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
        _tableView.contentInset = UIEdgeInsetsMake(0, 0, 110, 0);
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
        UIButton *add = [UIButton buttonWithType:UIButtonTypeSystem];
        add.frame = CGRectMake(ScreenWidth - 52, StatusBarHeight + 5, 44, 44);
        add.tintColor = MainColor;
        add.accessibilityLabel = @"导入本地文件";
        UIImageSymbolConfiguration *symbol = [UIImageSymbolConfiguration configurationWithPointSize:24 weight:UIImageSymbolWeightMedium];
        [add setImage:[UIImage systemImageNamed:@"plus.circle" withConfiguration:symbol] forState:UIControlStateNormal];
        [add addTarget:self action:@selector(chooseFiles) forControlEvents:UIControlEventTouchUpInside];
        [_topView addSubview:add];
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
        _searchView = [[UIView alloc] initWithFrame:CGRectMake(self.header.right + LeftMargin, StatusBarHeight + 7, ScreenWidth - self.header.right - LeftMargin - 58, 40)];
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
        [_textView addTarget:self action:@selector(textChanged:) forControlEvents:UIControlEventEditingChanged];
        _textView.placeholder = @"搜索";
        _textView.font = FONT(15);
        _textView.textColor = TextBlackColor;
        _textView.textAlignment = NSTextAlignmentLeft;
        _textView.clearButtonMode = UITextFieldViewModeWhileEditing;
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

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat keyboardTop = self.view.keyboardLayoutGuide.layoutFrame.origin.y;
    CGFloat bottom = keyboardTop > 0 ? MIN(keyboardTop, self.contentView.height) : self.contentView.height;
    self.tableView.height = MAX(0, bottom - self.topView.bottom);
}

- (void)chooseFiles {
    [self.view endEditing:YES];
    UTType *lyrics = [UTType typeWithFilenameExtension:@"lrc"] ?: UTTypePlainText;
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc]
        initForOpeningContentTypes:@[UTTypeMP3, lyrics, UTTypeZIP] asCopy:YES];
    picker.allowsMultipleSelection = YES;
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    if (!urls.count) return;
    if (urls.count == 1) {
        NSURL *url = urls.firstObject;
        void (^open)(void) = ^{
            [MusicManager openLocalFile:url title:url.lastPathComponent.stringByDeletingPathExtension];
        };
        if (controller.transitionCoordinator) {
            [controller.transitionCoordinator animateAlongsideTransition:nil completion:^(id<UIViewControllerTransitionCoordinatorContext> context) {
                open();
            }];
        } else {
            open();
        }
        return;
    }
    NSMutableArray *items = [NSMutableArray arrayWithCapacity:urls.count];
    for (NSURL *url in urls) {
        if (![url.pathExtension.lowercaseString isEqualToString:@"mp3"]) {
            [Tools showToast:@"可批量选择 MP3，歌词或压缩包请单独导入"];
            return;
        }
        [items addObject:@{@"name":url.lastPathComponent.stringByDeletingPathExtension, @"path":url.path, @"readTags":@YES}];
    }
    [Tools showToast:@"正在导入歌曲…"];
    [MusicManager importFiles:items completion:^(NSUInteger count) {
        [Tools showToast:[NSString stringWithFormat:@"已导入 %lu / %lu 首歌曲", (unsigned long)count, (unsigned long)items.count]];
    }];
}

- (void)calcelBtnClick {
    [self.view endEditing:YES];
    self.textView.text = @"";
    [self.view endEditing:YES];
    [self search:@""];
}

- (void)textChanged:(UITextField *)field {
    if (!field.markedTextRange) [self search:field.text];
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self.view endEditing:YES];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self.view endEditing:YES];
    return YES;
}

- (void)search:(NSString *)string {
    [self.searchTask cancel];
    self.calcelBtn.hidden = !string.length;
    if (!string.length) {
        self.playList = self.musicList;
        [self.tableView reloadData];
        return;
    }
    kWeakself;
    self.searchTask = [MusicManager searchIDs:self.musicList query:string completion:^(NSArray *result) {
        weakSelf.playList = result;
        [weakSelf.tableView reloadData];
    }];
}

- (UIContextMenuConfiguration *)tableView:(UITableView *)tableView contextMenuConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point  API_AVAILABLE(ios(13.0)){
    if (indexPath.row >= self.playList.count) return nil;
    NSString *track = self.playList[indexPath.row];
    UIContextMenuConfiguration *configuration = [UIContextMenuConfiguration configurationWithIdentifier:nil previewProvider:nil actionProvider:^UIMenu * _Nullable(NSArray<UIMenuElement *> * _Nonnull suggestedActions) {
        UIAction *edit = [UIAction actionWithTitle:@"编辑" image:nil identifier:nil handler:^(UIAction * _Nonnull action) {
            [MusicManager editMusic:track];
        }];
        UIAction *addTo = [UIAction actionWithTitle:@"添加到歌单" image:nil identifier:nil handler:^(UIAction * _Nonnull action) {
            [self addMusicToSongList:track];
        }];
        UIAction *remove = [UIAction actionWithTitle:@"删除" image:[UIImage systemImageNamed:@"trash"] identifier:nil handler:^(UIAction *action) {
            [self deleteMusic:track];
        }];
        remove.attributes = UIMenuElementAttributesDestructive;
        return [UIMenu menuWithTitle:@"" children:[MusicManager getMusicWithId:track] ? @[edit, addTo, remove] : @[remove]];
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
    [alertVC addAction:[UIAlertAction actionWithTitle:@"新建歌单" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        EditSongListAlert *editor = [[EditSongListAlert alloc] initWithName:@""];
        editor.created = ^(NSString *name) { [MusicManager addMusic:musicId toSongList:name]; };
        [editor show];
    }]];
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
    NSString *empty = self.textView.text.length ? @"没有找到匹配的歌曲或歌手" : @"还没有歌曲\n点右上角的加号导入 MP3 或 ZIP 文件";
    [Tools setEmptyMessage:self.playList.count ? nil : empty table:tableView];
    return self.playList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MusicListCell *cell = [MusicListCell musicCellWithTableView:tableView cellId:@"Home"];
    [cell loadMusic:self.playList[indexPath.row]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.playList.count || self.navigationController.transitionCoordinator ||
        [self.navigationController.viewControllers containsObject:PlayVC]) return;
    NSString *musicID = self.playList[indexPath.row];
    [PlayVC selectTrack:musicID queue:self.musicList source:@"Home" name:nil];
    if ([PlayVC.playingMusic isEqualToString:musicID]) [self.navigationController pushViewController:PlayVC animated:YES];
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tableView trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.playList.count) return nil;
    NSString *musicId = self.playList[indexPath.row];
    UIContextualAction *delete = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"删除" handler:^(UIContextualAction * _Nonnull action, __kindof UIView * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
        completionHandler(NO);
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
        completionHandler(YES);
    }];
    like.backgroundColor = isLike ? TextLightGrayColor : MainColor;
    NSArray *actions = [MusicManager getMusicWithId:musicId] ? @[delete, like] : @[delete];
    UISwipeActionsConfiguration *config = [UISwipeActionsConfiguration configurationWithActions:actions];
    config.performsFirstActionWithFullSwipe = NO;
    return config;
}

- (void)deleteMusic:(NSString *)musicId {
    MusicModel *music = [MusicManager getMusicWithId:musicId];
    NSString *message = music ? @"删除本地歌曲，并从收藏和歌单中移除？" : @"歌曲信息不可用，是否从曲库中移除这条记录？";
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:music.name message:message preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
    UIAlertAction *sure = [UIAlertAction actionWithTitle:@"删除" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        [MusicManager deleteMusic:musicId];
    }];
    [alertVC addAction:cancel];
    [alertVC addAction:sure];
    [VC presentViewController:alertVC animated:YES completion:nil];
}

- (void)musicChanged:(NSNotification *)noti {
    for (NSIndexPath *path in self.tableView.indexPathsForVisibleRows) {
        MusicListCell *cell = (MusicListCell *)[self.tableView cellForRowAtIndexPath:path];
        if (path.row < self.playList.count) [cell loadMusic:self.playList[path.row]];
    }
}

- (void)likeListUpdate:(NSNotification *)noti {
    [self.tableView reloadData];
}

- (void)musicListUpdate:(NSNotification *)noti {
    self.musicList = [MusicManager getAllMusicIds];
    [self search:self.textView.text];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
