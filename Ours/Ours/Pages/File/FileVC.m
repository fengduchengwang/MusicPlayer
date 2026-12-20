//
//  FileVC.m
//  Ours
//
//  Created by hao on 2023/5/6.
//

#import "FileVC.h"

@interface FileVC () <UITableViewDelegate, UITableViewDataSource>
@property (nonatomic, strong) UITableView *tableView;
@end

@implementation FileVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"files mamager";
    self.contentView.scrollEnabled = NO;
    [self.contentView addSubview:self.tableView];
    [self.contentView addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(loadUI:)]];
}

- (void)loadUI:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [self.contentView addSubview:self.tableView];
    }
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:self.contentView.bounds style:UITableViewStyleGrouped];
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.rowHeight = 70;
        _tableView.separatorColor = ShadowGrayColor;
    }
    return _tableView;
}

#pragma mark UITableViewDelegate & UITableViewDataSource

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        [VC showViewControllerWithName:@"PhotoFileVC" param:@{@"type":@"1"}];
    }else if (indexPath.row == 1) {
        [VC showViewControllerWithName:@"PhotoFileVC" param:@{@"type":@"2"}];
    }else if (indexPath.row == 2) {
        [VC showViewControllerWithName:@"PhotoFileVC" param:@{@"type":@"3"}];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 3;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellID = @"CellID";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellID];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:cellID];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    if (indexPath.row == 0) {
        cell.textLabel.text = @"photos";
    }else if (indexPath.row == 1) {
        cell.textLabel.text = @"videos";
    }else if (indexPath.row == 2) {
        cell.textLabel.text = @"audios";
    }
    return cell;
}

@end
