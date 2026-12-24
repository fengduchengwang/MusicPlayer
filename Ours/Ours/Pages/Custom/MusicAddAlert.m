//
//  MusicAddAlert.m
//  Ours
//
//  Created by hao on 2023/5/12.
//

#import "MusicAddAlert.h"
#import "AddLrcCell.h"

@interface MusicAddAlert () <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIScrollViewDelegate>
@property (nonatomic, strong) UIView *topView;
@property (nonatomic, strong) NSMutableDictionary *info;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UITextField *textView;
@property (nonatomic, copy) NSArray *musicList;
@property (nonatomic, strong) NSOperation *searchTask;
@property (nonatomic, copy) NSArray *searchList;
@property (nonatomic, strong) NSMutableArray *selectedList;
@property (nonatomic, copy) NSString *listName;
@end

@implementation MusicAddAlert

- (id)initWithName:(NSString *)listName {
    self = [super init];
    if (self) {
        self.backgroundColor = ClearColor;
        self.listName = listName;
        NSMutableArray *available = [MusicManager.getAllMusicIds mutableCopy];
        [available removeObjectsInArray:[MusicManager getSongListWithName:listName]];
        self.musicList = available;
        self.searchList = self.musicList;
        self.selectedList = [NSMutableArray array];
        [self loadUI];
    }
    return self;
}

- (void)loadUI {
    self.frame = CGRectMake(0, 0, ScreenWidth, ScreenHeight);
    UIButton *bgGrayView = [UIButton buttonWithType:UIButtonTypeCustom];
    bgGrayView.frame = self.bounds;
    bgGrayView.backgroundColor = [UIColor blackColor];
    bgGrayView.alpha = 0.5;
    [bgGrayView addTarget:self action:@selector(hide) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:bgGrayView];
    
    _topView = [[UIView alloc] initWithFrame:CGRectMake(0, NavigationBarHeight, self.width, ScreenHeight - NavigationBarHeight + 20)];
    _topView.backgroundColor = UIColor.whiteColor;
    [self addSubview:_topView];
    
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 0, _topView.width - 40, 55)];
    title.textColor = TextBlackColor;
    title.font = FONT_BOLD(18);
    title.text = @"选择歌曲";
    title.textAlignment = NSTextAlignmentCenter;
    [_topView addSubview:title];
    
    UIView *barView = [[UIView alloc] initWithFrame:CGRectMake(20, title.bottom, _topView.width - 40, 40)];
    barView.backgroundColor = BGColor;
    [barView showRadius:20];
    [_topView addSubview:barView];
    
    UIButton *searchIcon = [UIButton buttonWithType:UIButtonTypeCustom];
    searchIcon.frame = CGRectMake(0, 0, 40, 40);
    [searchIcon setImage:ImageWithName(@"ic_chatgroup_search") forState:UIControlStateNormal];
    [barView addSubview:searchIcon];
    
    _textView = [[UITextField alloc] initWithFrame:CGRectMake(searchIcon.right, 0, barView.width - searchIcon.right, barView.height)];
    _textView.keyboardType = UIKeyboardTypeDefault;
    _textView.returnKeyType = UIReturnKeySearch;
    _textView.inputAccessoryView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0)];
    _textView.delegate = self;
    [_textView addTarget:self action:@selector(textChanged:) forControlEvents:UIControlEventEditingChanged];
    _textView.placeholder = @"搜索";
    _textView.font = FONT(13);
    _textView.textColor = TextBlackColor;
    _textView.textAlignment = NSTextAlignmentLeft;
    _textView.clearButtonMode = UITextFieldViewModeWhileEditing;
    [barView addSubview:_textView];
    
    [_topView addSubview:self.tableView];
    
    CGFloat itemWidth = (_topView.width - 60)/2;
    UIButton *cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    cancelBtn.backgroundColor = UIColor.whiteColor;
    cancelBtn.frame = CGRectMake(20, self.tableView.bottom + 5, itemWidth - 50, 44);
    [cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    [cancelBtn setTitleColor:MainColor forState:UIControlStateNormal];
    [cancelBtn addTarget:self action:@selector(cancelAction) forControlEvents:UIControlEventTouchUpInside];
    [cancelBtn showRadius:20];
    cancelBtn.layer.borderColor = MainColor.CGColor;
    cancelBtn.layer.borderWidth = 0.8;
    [_topView addSubview:cancelBtn];
    
    UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    saveBtn.backgroundColor = MainColor;
    saveBtn.frame = CGRectMake(cancelBtn.right + 20, self.tableView.bottom + 5, itemWidth + 50, 44);
    [saveBtn setTitle:StrFormat(@"添加到%@", self.listName) forState:UIControlStateNormal];
    [saveBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [saveBtn addTarget:self action:@selector(saveAction) forControlEvents:UIControlEventTouchUpInside];
    [saveBtn showRadius:20];
    [_topView addSubview:saveBtn];
    
    [_topView showRadius:20];
    self.alpha = 0;
}

- (void)cancelAction {
    [self hide];
}

- (void)saveAction {
    if (!self.selectedList.count) { [Tools showToast:@"请先选择歌曲"]; return; }
    if (self.saveBlock) {
        self.saveBlock([self.selectedList copy]);
    }
    [self hide];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 55 + 60, ScreenWidth, _topView.height - 55 - 64 - SafeAreaBottomHeight - 20 - 60) style:UITableViewStyleGrouped];
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorColor = ClearColor;
        _tableView.rowHeight = 70;
        _tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0.1)];
    }
    return _tableView;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0.1;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSString *empty = self.textView.text.length ? @"没有找到匹配的歌曲" : @"暂无可选歌曲";
    [Tools setEmptyMessage:self.searchList.count ? nil : empty table:tableView];
    return self.searchList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    AddLrcCell *cell = [AddLrcCell musicCellWithTableView:tableView];
    NSString *mid = self.searchList[indexPath.row];
    [cell loadMusic:mid select:[self.selectedList containsObject:mid]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *mid = self.searchList[indexPath.row];
    if ([self.selectedList containsObject:mid]) {
        [self.selectedList removeObject:mid];
    }else {
        [self.selectedList addObject:mid];
    }
    [tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
}

- (void)textChanged:(UITextField *)field {
    if (!field.markedTextRange) [self search:field.text];
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self endEditing:YES];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self endEditing:YES];
    return YES;
}

- (void)search:(NSString *)string {
    [self.searchTask cancel];
    if (!string.length) {
        self.searchList = self.musicList;
        [self.tableView reloadData];
        return;
    }
    kWeakself;
    self.searchTask = [MusicManager searchIDs:self.musicList query:string completion:^(NSArray *result) {
        weakSelf.searchList = result;
        [weakSelf.tableView reloadData];
    }];
}

- (void)show {
    [UIView animateWithDuration:0.3 animations:^{
        self.alpha = 1;
    }];
    [TopWindow addSubview:self];
}

- (void)hide {
    [self.searchTask cancel];
    [self endEditing:YES];
    self.userInteractionEnabled = NO;
    [UIView animateWithDuration:0.3 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}


@end
