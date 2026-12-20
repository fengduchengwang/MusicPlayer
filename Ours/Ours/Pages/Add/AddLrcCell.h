//
//  AddLrcCell.h
//  Ours
//
//  Created by hao on 2023/4/4.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddLrcCell : UITableViewCell
- (void)loadMusic:(NSString *)musicid select:(BOOL)select;
+ (instancetype)musicCellWithTableView:(UITableView *)tableView;
@end

NS_ASSUME_NONNULL_END
