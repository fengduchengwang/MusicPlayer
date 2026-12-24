//
//  LikeVC.m
//  Ours
//
//  Created by hao on 2023/1/4.
//

#import "LikeVC.h"
#import "MusicModel.h"
#import "MusicListCell.h"
#import "PlayerVC.h"

@interface LikeVC ()<UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray *musicList;
@end

@implementation LikeVC

- (void)loadView {
    [super loadView];
    [self loadData];
    [self loadUI];
}

- (void)loadData {
    self.musicList = [MusicManager getLikeMusicIds];
}

- (void)loadUI {
    self.contentView.scrollEnabled = NO;
    [self.contentView addSubview:self.tableView];
    [self setContentScrollView:self.tableView forEdge:NSDirectionalRectEdgeBottom];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"我的收藏";
    [self.navBar hideLeftBtn];
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.navBar.bounds;
    gradient.colors = @[(id)COLORA(0, 153, 255, 0.2).CGColor, (id)COLORA(0, 153, 255, 0.01).CGColor];
    gradient.startPoint = CGPointMake(0, 0);
    gradient.endPoint = CGPointMake(0, 1);
    [self.navBar.layer insertSublayer:gradient atIndex:0];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicChanged:) name:@"MusicChanged" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(likeListUpdate:) name:@"LikeListUpdate" object:nil];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:self.contentView.bounds style:UITableViewStyleGrouped];
        _tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentAlways;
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
    [Tools setEmptyMessage:self.musicList.count ? nil : @"还没有收藏\n左滑歌曲或在播放页点爱心即可收藏" table:tableView];
    return self.musicList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MusicListCell *cell = [MusicListCell musicCellWithTableView:tableView cellId:@"Like"];
    [cell loadMusic:self.musicList[indexPath.row]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.musicList.count || self.navigationController.transitionCoordinator ||
        [self.navigationController.viewControllers containsObject:PlayVC]) return;
    NSString *musicID = self.musicList[indexPath.row];
    [PlayVC selectTrack:musicID queue:self.musicList source:@"Like" name:nil];
    if ([PlayVC.playingMusic isEqualToString:musicID]) [self.navigationController pushViewController:PlayVC animated:YES];
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tableView trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *track = self.musicList[indexPath.row];
    UIContextualAction *like = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"取消收藏" handler:^(UIContextualAction * _Nonnull action, __kindof UIView * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
        [MusicManager cancelLikeMusic:track];
        completionHandler(YES);
    }];
    like.backgroundColor = TextLightGrayColor;
    
    UIContextualAction *top = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"置顶" handler:^(UIContextualAction * _Nonnull action, __kindof UIView * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
        [MusicManager likeMusicToTop:track];
        completionHandler(YES);
    }];
    top.backgroundColor = MainColor;
    
    UISwipeActionsConfiguration *config = [UISwipeActionsConfiguration configurationWithActions:@[like, top]];
    config.performsFirstActionWithFullSwipe = NO;
    return config;
}

- (void)musicChanged:(NSNotification *)noti {
    [self.tableView reloadData];
}

- (void)likeListUpdate:(NSNotification *)noti {
    self.musicList = [MusicManager getLikeMusicIds];
    [self.tableView reloadData];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
