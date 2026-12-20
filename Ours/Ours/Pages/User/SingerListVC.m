//
//  SingerListVC.m
//  Ours
//
//  Created by hao on 2023/4/27.
//

#import "SingerListVC.h"
#import "SingerListCell.h"

@interface SingerListVC () <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray *singerList;
@end

@implementation SingerListVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"歌手列表";
    self.contentView.scrollEnabled = NO;
    self.singerList = [[MusicManager getLAllSingers] sortedArrayUsingComparator:^NSComparisonResult(NSString *str1, NSString *str2) {
        return [NotNull(str1) localizedCompare:NotNull(str2)];
    }];
    [self.contentView addSubview:self.tableView];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, self.contentView.height) style:UITableViewStyleGrouped];
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorColor = ClearColor;
        _tableView.rowHeight = 60;
        _tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0.1)];
    }
    return _tableView;
}

#pragma mark UITableViewDelegate & UITableViewDataSource

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *singer = self.singerList[indexPath.row];
    NSArray *musicIds = [MusicManager getSingerMusics:singer];
    [VC showViewControllerWithName:SingerMusicListPage param:@{@"musicList":musicIds, @"name":NotNull(singer)}];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.singerList.count;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    SingerListCell *cell = [SingerListCell singerCellWithTableView:tableView cellId:@"SingerList"];
    [cell loadMusic:self.singerList[indexPath.row] index:indexPath.row];
    return cell;
}

@end
