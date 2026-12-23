//
//  MusicListCell.h
//  ZYMusicPlayer
//
//  Created by 王志盼 on 15/10/25.
//  Copyright © 2015年 王志盼. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface MusicListCell : UITableViewCell
- (void)loadMusic:(NSString *)musicid;
+ (instancetype)musicCellWithTableView:(UITableView *)tableView cellId:(NSString *)cellId;
@end
