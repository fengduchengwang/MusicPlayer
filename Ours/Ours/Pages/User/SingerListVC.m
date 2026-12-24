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
@property (nonatomic, strong) NSMutableDictionary *sortedSingers;
@property (nonatomic, strong) NSMutableArray *indexList;
@property (nonatomic, copy) NSDictionary<NSString *, NSArray *> *groups;
@property (nonatomic, assign) NSUInteger generation;
@end

@implementation SingerListVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"歌手列表";
    self.sortedSingers = [NSMutableDictionary dictionary];
    self.indexList = [NSMutableArray array];
    
    self.contentView.scrollEnabled = NO;
    [self.contentView addSubview:self.tableView];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(refreshSingers) name:@"MusicListUpdate" object:nil];
    [self refreshSingers];
}

- (void)refreshSingers {
    NSUInteger generation = ++_generation;
    kWeakself;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSDictionary *groups = MusicManager.singerGroups;
        NSArray *names = [groups.allKeys sortedArrayUsingSelector:@selector(localizedStandardCompare:)];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakSelf.generation != generation) return;
            weakSelf.groups = groups;
            weakSelf.singerList = names;
            [weakSelf sortData];
            [Tools setEmptyMessage:names.count ? nil : @"暂无歌手" table:weakSelf.tableView];
            [weakSelf.tableView reloadData];
        });
    });
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, self.contentView.height) style:UITableViewStyleGrouped];
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorColor = ClearColor;
        _tableView.rowHeight = 50;
        _tableView.sectionHeaderHeight = 0;
        _tableView.sectionFooterHeight = 0;
        _tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0.1)];
    }
    return _tableView;
}

#pragma mark UITableViewDelegate & UITableViewDataSource

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSMutableArray *arr = self.sortedSingers[self.indexList[indexPath.section]];
    NSString *singer = arr[indexPath.row];
    NSArray *musicIds = self.groups[singer];
    [VC showViewControllerWithName:SingerMusicListPage param:@{@"musicList":musicIds, @"name":NotNull(singer)}];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSMutableArray *arr = self.sortedSingers[self.indexList[section]];
    return arr.count;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.indexList.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 30;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.1;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    if (self.indexList.count > section) {
        UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 30)];
        header.backgroundColor = UIColor.whiteColor;
        UILabel *indexLabel = [[UILabel alloc] initWithFrame:CGRectMake(LeftMargin, 0, SafeWidth, 30)];
        indexLabel.text = self.indexList[section];
        indexLabel.textColor = MainColor;
        indexLabel.font = FONT_BOLD(16);
        [header addSubview:indexLabel];
        return header;
    }
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    SingerListCell *cell = [SingerListCell singerCellWithTableView:tableView cellId:@"SingerList"];
    NSMutableArray *arr = self.sortedSingers[self.indexList[indexPath.section]];
    NSString *singer = arr[indexPath.row];
    NSInteger count = self.groups[singer].count;
    [cell loadMusic:singer count:count];
    return cell;
}

- (NSArray *)sectionIndexTitlesForTableView:(UITableView *)tableView{
    return self.indexList;
}

- (NSInteger)tableView:(UITableView *)tableView sectionForSectionIndexTitle:(NSString *)title atIndex:(NSInteger)index{
    return index;
}

- (void)sortData {
    [self.sortedSingers removeAllObjects];
    [self.indexList removeAllObjects];
    
    for (NSString *name in self.singerList) {
        [self firstCharactor:name];
    }
    NSArray *sortIndexArray = [self.indexList sortedArrayUsingComparator:^NSComparisonResult(NSString *string1, NSString *string2){
        return [string1 localizedCompare:string2];
    }];
    self.indexList = [NSMutableArray arrayWithArray:sortIndexArray];
    if ([self.indexList containsObject:@"#"]) {
        [self.indexList removeObject:@"#"];
        [self.indexList addObject:@"#"];
    }
}

- (void)firstCharactor:(NSString *)name {
    if (name.length == 0) {
        [self insertIndex:@"#" model:name];
        return;
    }
    NSString *firstString = [name substringWithRange:[name rangeOfComposedCharacterSequenceAtIndex:0]];
    if ([Tools isLetters:firstString] || [Tools isChineseCharacter:firstString]) {
        NSMutableString *str = [NSMutableString stringWithString:firstString];
        CFStringTransform((CFMutableStringRef) str, NULL, kCFStringTransformMandarinLatin, NO);
        CFStringTransform((CFMutableStringRef)str, NULL, kCFStringTransformStripDiacritics, NO);
        NSString *pinYin = [str capitalizedString];
        [self insertIndex:pinYin.length ? [pinYin substringToIndex:1] : @"#" model:name];
    }else {
        [self insertIndex:@"#" model:name];
    }
}

- (void)insertIndex:(NSString *)index model:(NSString *)name {
    NSMutableArray *array = self.sortedSingers[index];
    if (array) {
        [array addObject:name];
    }else {
        NSMutableArray *contacts = [NSMutableArray array];
        [contacts addObject:name];
        self.sortedSingers[index] = contacts;
        [self.indexList addObject:index];
    }
}

@end
