//
//  HomeVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "LrcCell.h"
#import "PlayerVC.h"

@implementation LrcCell

+ (instancetype)lrcCellWithTableView:(UITableView *)tableView {
    LrcCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LrcCell"];
    if (cell == nil) {
        cell = [[self alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"LrcCell"];
    }
    return cell;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.backgroundColor = [UIColor clearColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.textLabel.textColor = [UIColor whiteColor];
        self.textLabel.textAlignment = NSTextAlignmentCenter;
        self.textLabel.font = [UIFont systemFontOfSize:13];
        self.textLabel.numberOfLines = 0;
        self.textLabel.userInteractionEnabled = YES;
        UITapGestureRecognizer *doubleTap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(doubleTap)];
        doubleTap.numberOfTapsRequired = 2;
        [self.textLabel addGestureRecognizer:doubleTap];
    }
    return self;
}

- (void)doubleTap {
    NSArray *times = [_lrcLine.time componentsSeparatedByString:@":"];
    if (times.count == 2) {
        NSInteger min = [times[0] integerValue];
        double sec = [times[1] doubleValue];
        double time = min*60.0 + sec;
        [PlayVC seekToTime:time];
    }
}

- (void)setLrcLine:(LrcLine *)lrcLine {
    _lrcLine = lrcLine;
    self.textLabel.text = lrcLine.word;
}

- (void)layoutSubviews {
    [super layoutSubviews];
}

@end
