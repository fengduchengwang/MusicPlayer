//
//  UserVC.m
//  Ours
//
//  Created by hao on 2023/4/24.
//

#import "UserVC.h"
#import "SearchVC.h"
#import "ListView.h"
#import "EditSongListAlert.h"
#import "PlayerVC.h"
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

@interface UserVC () <UIDocumentPickerDelegate>
@property (nonatomic, strong) UIView *header;
@property (nonatomic, strong) UIView *list;
@property (nonatomic, strong) UIView *customList;
@property (nonatomic, strong) UIView *functionList;
@property (nonatomic, assign) NSUInteger singerGeneration;
@property (nonatomic, strong) NSNumber *singerCount;

@end

@implementation UserVC

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.navBar.leftBtn setImage:nil forState:UIControlStateNormal];
    UIImageView *leftImage = [[UIImageView alloc] initWithFrame:CGRectMake(15, StatusBarHeight + 8, 25, 25)];
    leftImage.image = [Tools resetImageName:@"ic_graymore" color:UIColor.blackColor];
    leftImage.userInteractionEnabled = NO;
    [self.navBar addSubview:leftImage];
    
    UIImageView *rightImage = [[UIImageView alloc] initWithFrame:CGRectMake(ScreenWidth - 15 - 25, StatusBarHeight + 8, 25, 25)];
    rightImage.userInteractionEnabled = NO;
    rightImage.image = [Tools resetImageName:@"ic_graysearch" color:UIColor.blackColor];
    [self.navBar addSubview:rightImage];
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.navBar.bounds;
    gradient.colors = @[(id)COLORA(0, 153, 255, 0.2).CGColor, (id)COLORA(0, 153, 255, 0.01).CGColor];
    gradient.startPoint = CGPointMake(0, 0);
    gradient.endPoint = CGPointMake(0, 1);
    [self.navBar.layer insertSublayer:gradient atIndex:0];
    
    [self.navBar showRightBtn];
    self.navBar.leftBtn.accessibilityLabel = @"编辑个人信息";
    self.navBar.rightBtn.accessibilityLabel = @"搜索";
    self.navBar.rightBtnClick = ^{
        SearchVC *search = [[SearchVC alloc] init];
        search.modalPresentationStyle = UIModalPresentationPageSheet;
        search.navigationBarHidden = YES;
        [VC presentViewController:search animated:YES completion:nil];
    };
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(userInfoUpdate) name:@"UserInfoUpdate" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicListUpdate) name:@"MusicListUpdate" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(songListUpdate) name:@"SongListUpdate" object:nil];
}

- (void)songListUpdate {
    [self loadCustomList];
}

- (void)userInfoUpdate {
    [self loadHeader];
}

- (void)musicListUpdate {
    [self loadHeader];
    [self updateSingers];
}

- (void)backBtnClick:(UIButton *)btn {
    [VC showViewControllerWithName:UserEditPage];
}

- (void)loadView {
    [super loadView];
    [self loadUI];
}

- (void)loadUI {
    self.contentView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentAlways;
    self.contentView.alwaysBounceVertical = YES;
    [self setContentScrollView:self.contentView forEdge:NSDirectionalRectEdgeBottom];
    _header = [[UIView alloc] initWithFrame:CGRectMake(LeftMargin, 12, SafeWidth, 90)];
    _header.backgroundColor = UIColor.whiteColor;
    [_header showRadius:20];
    [self.contentView addSubview:_header];
    
    _list = [[UIView alloc] initWithFrame:CGRectMake(LeftMargin, _header.bottom + 12, SafeWidth, 2*60)];
    _list.backgroundColor = UIColor.whiteColor;
    [_list showRadius:10];
    [self.contentView addSubview:_list];
    
    _customList = [[UIView alloc] initWithFrame:CGRectMake(LeftMargin, _list.bottom + 12, SafeWidth, 0)];
    _customList.backgroundColor = UIColor.whiteColor;
    [_customList showRadius:10];
    [self.contentView addSubview:_customList];
    
    _functionList = [[UIView alloc] initWithFrame:CGRectMake(LeftMargin, _customList.bottom + 12, SafeWidth, 1*60)];
    _functionList.backgroundColor = UIColor.whiteColor;
    [_functionList showRadius:10];
    [self.contentView addSubview:_functionList];
    
    [self loadHeader];
    [self updateSingers];
    [self loadCustomList];
    [self loadFunctionList];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(loadFunctionList) name:@"SleepTimerEnded" object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(loadList) name:@"LikeListUpdate" object:nil];
}

- (void)loadHeader {
    [_header.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    UIImage *image = [CacheManager objectForKey:@"UserHeaderImage"];
    NSString *nameString = [CacheManager stringValueForKey:@"UserName"];
    NSInteger songCount = [MusicManager getAllMusicIds].count;
    nameString = nameString?:@"星河";
    UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectMake(15, 15, 60, 60)];
    if (image) {
        imageView.image = image;
    }else {
        imageView.image = ImageWithName(@"header");
    }
    [imageView showRadius:imageView.height/2];
    [_header addSubview:imageView];
    
    ImageTextBtn *name = [[ImageTextBtn alloc] initWithFrame:CGRectMake(imageView.right + 10, 15, 200, 35) title:nameString color:TextBlackColor font:18 icon:@"ic_star"];
    name.titleLabel.font = FONT_BOLD(18);
    name.type = NLHaoBtnType7;
    [_header addSubview:name];
    
    UILabel *desc = [[UILabel alloc] initWithFrame:CGRectMake(imageView.right + 10, 45, 200, 25)];
    desc.textColor = TextGrayColor;
    desc.font = FONT(12);
    desc.text = StrFormat(@"你的歌单一共有%@首歌", @(songCount));
    [_header addSubview:desc];
}

- (void)updateSingers {
    [self loadList];
    NSUInteger generation = ++_singerGeneration;
    kWeakself;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSUInteger count = MusicManager.singerGroups.count;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakSelf.singerGeneration != generation) return;
            weakSelf.singerCount = @(count);
            [weakSelf loadList];
        });
    });
}

- (void)loadList {
    [_list.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];

    NSInteger likeCount = [MusicManager getLikeMusicIds].count;
    NSString *singerCount = self.singerCount != nil ? StrFormat(@"%@人", self.singerCount) : @"…";
    NSArray *arr = @[@{@"title":@"收藏", @"desc":StrFormat(@"%ld首", likeCount), @"icon":@"tab_music_like"}, @{@"title":@"歌手", @"desc":singerCount, @"icon":@"ic_singer_list"}];
    for (int i = 0; i < arr.count; i++) {
        NSDictionary *dic = arr[i];
        ListView *btn = [[ListView alloc] initWithFrame:CGRectMake(0, 60*i, _list.width, 60) dic:dic];
        btn.tag = i;
        [btn addTarget:self action:@selector(listAction:) forControlEvents:UIControlEventTouchUpInside];
        [_list addSubview:btn];
        if (i < arr.count - 1) {
            UIView *line = [[UIView alloc] initWithFrame:CGRectMake(30, btn.height - 1, _list.width - 55, 0.8)];
            line.backgroundColor = LineGrayColor;
            [btn addSubview:line];
        }
    }
}
 
- (void)loadCustomList {
    [_customList.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    NSMutableArray *infos = [NSMutableArray array];
    NSArray *songList = [MusicManager getSongListNames];
    for (int i = 0; i < songList.count; i++) {
        NSString *name = songList[i];
        NSInteger count = [MusicManager getSongListWithName:name].count;
        NSMutableDictionary *dic = [NSMutableDictionary dictionary];
        dic[@"title"] = name;
        dic[@"desc"] = StrFormat(@"%@首", @(count));
        dic[@"icon"] = @"tab_home";
        [infos addObject:dic];
    }
    _customList.height = infos.count * 60 + 60;
    for (int i = 0; i < infos.count; i++) {
        NSDictionary *dic = infos[i];
        ListView *btn = [[ListView alloc] initWithFrame:CGRectMake(0, 60*i, _list.width, 60) dic:dic];
        btn.tag = i;
        [btn addTarget:self action:@selector(customListAction:) forControlEvents:UIControlEventTouchUpInside];
        [btn addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(songListLongPress:)]];
        [_customList addSubview:btn];
        UIView *line = [[UIView alloc] initWithFrame:CGRectMake(30, btn.height - 1, _list.width - 55, 0.8)];
        line.backgroundColor = LineGrayColor;
        [btn addSubview:line];
    }
    UIButton *addBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    addBtn.frame = CGRectMake((_customList.width - 44) / 2, infos.count * 60 + 8, 44, 44);
    addBtn.accessibilityLabel = @"添加";
    addBtn.accessibilityHint = @"选择添加歌单或添加资源";
    [addBtn setBackgroundImage:ImageWithName(@"ic_add_list") forState:UIControlStateNormal];
    [addBtn addTarget:self action:@selector(addBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    [_customList addSubview:addBtn];
    
    _functionList.y = _customList.bottom + 12;
    self.contentView.contentSize = CGSizeMake(self.contentView.width, _functionList.bottom + 20);
}

- (void)loadFunctionList {
    [_functionList.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    NSArray *arr = @[@{@"title":@"定时关闭", @"desc":PlayVC.sleepDeadline ? @"已开启" : @"未开启", @"icon":@"ic_timedown"}];
    for (int i = 0; i < arr.count; i++) {
        NSDictionary *dic = arr[i];
        ListView *btn = [[ListView alloc] initWithFrame:CGRectMake(0, 60*i, _list.width, 60) dic:dic];
        [btn.right setTitleColor:PlayVC.sleepDeadline ? MainColor : TextGrayColor forState:UIControlStateNormal];
        btn.tag = i;
        [btn addTarget:self action:@selector(timeAction:) forControlEvents:UIControlEventTouchUpInside];
        [_functionList addSubview:btn];
        if (i < arr.count - 1) {
            UIView *line = [[UIView alloc] initWithFrame:CGRectMake(30, btn.height - 1, _list.width - 55, 0.8)];
            line.backgroundColor = LineGrayColor;
            [btn addSubview:line];
        }
    }
}

- (void)addBtnClick:(UIButton *)sender {
    if (self.presentedViewController) return;
    UIAlertController *menu = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [menu addAction:[UIAlertAction actionWithTitle:@"添加歌单" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        EditSongListAlert *alert = [[EditSongListAlert alloc] initWithName:@""];
        [alert show];
    }]];
    kWeakself;
    [menu addAction:[UIAlertAction actionWithTitle:@"添加资源" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [weakSelf chooseFiles];
    }]];
    [menu addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    menu.popoverPresentationController.sourceView = sender;
    menu.popoverPresentationController.sourceRect = sender.bounds;
    [self presentViewController:menu animated:YES completion:nil];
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

- (void)songListLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        UIView *view = gesture.view;
        NSArray *songList = [MusicManager getSongListNames];
        if ((NSUInteger)view.tag >= songList.count) return;
        NSString *name = songList[view.tag];
        UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            NSLog(@"取消");
        }];
        UIAlertAction *edit = [UIAlertAction actionWithTitle:@"编辑歌单" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            EditSongListAlert *alert = [[EditSongListAlert alloc] initWithName:name];
            [alert show];
        }];
        UIAlertAction *delete = [UIAlertAction actionWithTitle:@"删除歌单" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self deleteSongList:name];
        }];
        
        [alertVC addAction:cancel];
        [alertVC addAction:edit];
        [alertVC addAction:delete];
        [VC presentViewController:alertVC animated:YES completion:nil];
    }
}

- (void)deleteSongList:(NSString *)listName {
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:StrFormat(@"确定要删除%@?", listName) message:nil preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        NSLog(@"取消");
    }];
    UIAlertAction *delete = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        [MusicManager deleteSongList:listName];
    }];
    
    [alertVC addAction:cancel];
    [alertVC addAction:delete];
    [VC presentViewController:alertVC animated:YES completion:nil];
}

- (void)listAction:(UIButton *)btn {
    if (btn.tag == 0) {
        [VC switchTabAtIndex:TabIndexLike];
    }else if (btn.tag == 1) {
        [VC showViewControllerWithName:SingerListPage];
    }
}

- (void)customListAction:(UIButton *)btn {
    NSArray *songList = [MusicManager getSongListNames];
    if ((NSUInteger)btn.tag >= songList.count) return;
    NSString *name = songList[btn.tag];
    [VC showViewControllerWithName:CustomListPage param:@{@"name":NotNull(name)}];
}

- (void)timeAction:(UIButton *)btn {
    NSString *time = nil;
    if (PlayVC.sleepDeadline) {
        double remaining = PlayVC.sleepDeadline.timeIntervalSinceNow;
        time = remaining > 0 ? [NSString stringWithFormat:@"还剩 %.0f 分钟", ceil(remaining / 60)] : @"将在本曲结束后停止播放";
    }
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:time ?: @"定时停止播放" message:@"计时结束后将播放完最后一曲" preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        NSLog(@"取消定时");
    }];
    UIAlertAction *ten = [UIAlertAction actionWithTitle:@"10分钟" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self closeAfterTime:10];
    }];
    UIAlertAction *twenty = [UIAlertAction actionWithTitle:@"20分钟" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self closeAfterTime:20];
    }];
    UIAlertAction *thirty = [UIAlertAction actionWithTitle:@"30分钟" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self closeAfterTime:30];
    }];
    UIAlertAction *oneHour = [UIAlertAction actionWithTitle:@"1小时" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self closeAfterTime:60];
    }];
    UIAlertAction *threeHour = [UIAlertAction actionWithTitle:@"3小时" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self closeAfterTime:180];
    }];
    UIAlertAction *close = [UIAlertAction actionWithTitle:@"关闭计时" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        PlayVC.sleepDeadline = nil;
        [self loadFunctionList];
        [Tools showToast:@"已关闭计时"];
    }];
    [alertVC addAction:cancel];
    [alertVC addAction:ten];
    [alertVC addAction:twenty];
    [alertVC addAction:thirty];
    [alertVC addAction:oneHour];
    [alertVC addAction:threeHour];
    [alertVC addAction:close];
    [VC presentViewController:alertVC animated:YES completion:nil];
}

- (void)closeAfterTime:(NSInteger)mins {
    PlayVC.sleepDeadline = [NSDate dateWithTimeIntervalSinceNow:mins * 60];
    [self loadFunctionList];
    [Tools showToast:[NSString stringWithFormat:@"%ld 分钟后播完当前歌曲即停止", (long)mins]];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
