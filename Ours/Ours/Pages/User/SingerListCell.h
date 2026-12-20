//
//  SingerListCell.h
//  Ours
//
//  Created by hao on 2023/4/27.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SingerListCell : UITableViewCell
- (void)loadMusic:(NSString *)name index:(NSInteger)index;
+ (instancetype)singerCellWithTableView:(UITableView *)tableView cellId:(NSString *)cellId;
@end

NS_ASSUME_NONNULL_END
