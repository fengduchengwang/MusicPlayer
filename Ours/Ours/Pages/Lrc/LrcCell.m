//
//  HomeVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "LrcCell.h"

@implementation LrcCell

+ (instancetype)lrcCellWithTableView:(UITableView *)tableView {
    LrcCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LrcCell"];
    if (cell == nil) {
        cell = [[self alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"LrcCell"];
    }
    return cell;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:@"LrcCell"]) {
        self.backgroundColor = [UIColor clearColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.textLabel.textColor = [UIColor whiteColor];
        self.textLabel.textAlignment = NSTextAlignmentCenter;
        self.textLabel.font = [UIFont systemFontOfSize:13];
        self.textLabel.numberOfLines = 0;
    }
    return self;
}

- (void)setLrcLine:(LrcLine *)lrcLine {
    _lrcLine = lrcLine;
    self.textLabel.text = lrcLine.word;
}

- (void)layoutSubviews {
    [super layoutSubviews];
}

@end
