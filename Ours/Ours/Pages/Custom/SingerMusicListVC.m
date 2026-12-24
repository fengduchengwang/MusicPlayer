//
//  SingerMusicListVC.m
//  Ours
//
//  Created by hao on 2023/4/27.
//

#import "SingerMusicListVC.h"
#import "MusicModel.h"
#import "MusicListCell.h"
#import "PlayerVC.h"

@interface SingerMusicListVC () <UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@end

@implementation SingerMusicListVC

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
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicChanged:) name:@"LikeListUpdate" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(musicChanged:) name:@"MusicChanged" object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(refreshGroup) name:@"MusicListUpdate" object:nil];
    [self loadUI];
}

- (void)refreshGroup {
    NSString *name = self.name;
    kWeakself;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSArray *ids = [MusicManager getSingerMusics:name];
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.musicList = ids;
            [weakSelf.tableView reloadData];
        });
    });
}

- (void)musicChanged:(NSNotification *)noti {
    [self.tableView reloadData];
}

- (void)loadUI {
    [self.contentView addSubview:self.tableView];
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
    [Tools setEmptyMessage:self.musicList.count ? nil : @"暂无歌曲" table:tableView];
    return self.musicList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MusicListCell *cell = [MusicListCell musicCellWithTableView:tableView cellId:@"Singer"];
    [cell loadMusic:self.musicList[indexPath.row]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.musicList.count || self.navigationController.transitionCoordinator ||
        [self.navigationController.viewControllers containsObject:PlayVC]) return;
    NSString *musicID = self.musicList[indexPath.row];
    [PlayVC selectTrack:musicID queue:self.musicList source:@"Singer" name:self.name];
    if ([PlayVC.playingMusic isEqualToString:musicID]) [self.navigationController pushViewController:PlayVC animated:YES];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
