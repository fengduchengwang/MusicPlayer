//
//  SingerListCell.m
//  Ours
//
//  Created by hao on 2023/4/27.
//

#import "SingerListCell.h"

@interface SingerListCell ()

@property (nonatomic, strong) UILabel *index;
@property (nonatomic, strong) UILabel *name;
@property (nonatomic, strong) UIView *line;
@property (nonatomic, strong) UIImageView *arrow;

@end

@implementation SingerListCell

+ (instancetype)singerCellWithTableView:(UITableView *)tableView cellId:(NSString *)cellId {
    SingerListCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (cell == nil) {
        cell = [[SingerListCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return cell;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        _index = [[UILabel alloc] initWithFrame:CGRectMake(LeftMargin, 15, 30, 30)];
        _index.textColor = TextBlackColor;
        _index.font = FONT(13);
        _index.textAlignment = NSTextAlignmentCenter;
        [self addSubview:_index];
        
        _name = [[UILabel alloc] initWithFrame:CGRectMake(LeftMargin + 30, 15, SafeWidth - 30 - 30, 30)];
        _name.textColor = TextBlackColor;
        _name.font = FONT_BOLD(15);
        _name.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_name];
        
        _arrow = [[UIImageView alloc] initWithFrame:CGRectMake(ScreenWidth - LeftMargin - 30, 15, 30, 30)];
        _arrow.image = ImageWithName(@"ic_right_row");
        [self addSubview:_arrow];
        
        _line = [[UIView alloc] initWithFrame:CGRectMake(LeftMargin + 30, 0, SafeWidth - 60, 0.7)];
        _line.backgroundColor = LineGrayColor;
        [self addSubview:_line];
    }
    return self;
}

- (void)loadMusic:(NSString *)name index:(NSInteger)index {
    _index.text = StrFormat(@"%@.", @(index + 1));
    _name.text = NotNull(name);
    _line.hidden = (index == 0);
}

@end
