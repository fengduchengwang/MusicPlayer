//
//  CustomListVC.m
//  Ours
//
//  Created by hao on 2023/4/27.
//

#import "CustomListVC.h"
#import "MusicModel.h"
#import "MusicListCell.h"
#import "PlayerVC.h"
#import "MusicAddAlert.h"

@interface CustomListVC () <UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray *musicList;
@end

@implementation CustomListVC

- (void)loadView {
    [super loadView];
    [self loadData];
    [self loadUI];
}

- (void)loadData {
    self.musicList = [MusicManager getSongListWithName:self.name];
}

- (void)loadUI {
    [self.contentView addSubview:self.tableView];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.name;
    self.contentView.scrollEnabled = NO;
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.navBar.bounds;
    gradient.colors = @[(id)COLORA(0, 153, 255, 0.2).CGColor, (id)COLORA(0, 153, 255, 0.01).CGColor];
    gradient.startPoint = CGPointMake(0, 0);
    gradient.endPoint = CGPointMake(0, 1);
    [self.navBar.layer insertSublayer:gradient atIndex:0];
    
    UIImageView *rightImage = [[UIImageView alloc] initWithFrame:CGRectMake(ScreenWidth - 15 - 35, StatusBarHeight + 5, 35, 35)];
    rightImage.userInteractionEnabled = NO;
    rightImage.image = [Tools resetImageName:@"ic_add_list" color:UIColor.blackColor];
    [self.navBar addSubview:rightImage];
    
    [self.navBar showRightBtn];
    kWeakself;
    self.navBar.rightBtnClick = ^{
        [weakSelf selectMusicAlert];
    };
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(songListUpdate:) name:@"SongListUpdate" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicChanged:) name:@"LikeListUpdate" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicChanged:) name:@"MusicChanged" object:nil];
}

- (void)selectMusicAlert {
    kWeakself;
    MusicAddAlert *alert = [[MusicAddAlert alloc] initWithName:self.name];
    alert.saveBlock = ^(NSArray *arr) {
        [weakSelf addMusics:arr];
    };
    [alert show];
}

- (void)addMusics:(NSArray *)arr {
    [MusicManager addMusicIDs:arr toSongList:self.name];
}

- (void)musicChanged:(NSNotification *)noti {
    [self.tableView reloadData];
}

- (void)songListUpdate:(NSNotification *)noti {
    self.musicList = [MusicManager getSongListWithName:self.name];
    [self.tableView reloadData];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, self.contentView.height) style:UITableViewStyleGrouped];
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorColor = ClearColor;
        _tableView.rowHeight = 70;
        _tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0.1)];
    }
    return _tableView;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    [Tools setEmptyMessage:self.musicList.count ? nil : @"歌单是空的\n点右上角的加号添加歌曲" table:tableView];
    return self.musicList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MusicListCell *cell = [MusicListCell musicCellWithTableView:tableView cellId:@"Custom"];
    [cell loadMusic:self.musicList[indexPath.row]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.musicList.count || self.navigationController.transitionCoordinator ||
        [self.navigationController.viewControllers containsObject:PlayVC]) return;
    NSString *musicID = self.musicList[indexPath.row];
    [PlayVC selectTrack:musicID queue:self.musicList source:@"Custom" name:self.name];
    if ([PlayVC.playingMusic isEqualToString:musicID]) [self.navigationController pushViewController:PlayVC animated:YES];
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tableView trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *track = self.musicList[indexPath.row];
    UIContextualAction *remove = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"从歌单移除" handler:^(UIContextualAction * _Nonnull action, __kindof UIView * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
        [MusicManager removeMusic:track fromSongList:self.name];
        completionHandler(YES);
    }];
    remove.backgroundColor = TextLightGrayColor;
    
    UISwipeActionsConfiguration *config = [UISwipeActionsConfiguration configurationWithActions:@[remove]];
    config.performsFirstActionWithFullSwipe = NO;
    return config;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
