//
//  SearchCell.h
//  Ours
//
//  Created by hao on 2023/4/20.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SearchCell : UITableViewCell
- (void)loadMusic:(NSDictionary *)dic index:(NSInteger)index;
- (void)loadDogMusic:(NSDictionary *)dic index:(NSInteger)index;
+ (instancetype)musicCellWithTableView:(UITableView *)tableView cellId:(NSString *)cellId;
@end

NS_ASSUME_NONNULL_END
