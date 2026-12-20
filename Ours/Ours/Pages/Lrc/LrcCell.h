//
//  HomeVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import <UIKit/UIKit.h>
#import "LrcLine.h"

@interface LrcCell : UITableViewCell
@property (nonatomic, strong) LrcLine *lrcLine;

+ (instancetype)lrcCellWithTableView:(UITableView *)tableView;
@end
