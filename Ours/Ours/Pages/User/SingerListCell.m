//
//  SingerListCell.m
//  Ours
//
//  Created by hao on 2023/4/27.
//

#import "SingerListCell.h"

@interface SingerListCell ()

@property (nonatomic, strong) UILabel *name;
@property (nonatomic, strong) UILabel *count;
@property (nonatomic, strong) UIView *line;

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
        _name = [[UILabel alloc] initWithFrame:CGRectMake(20, 10, SafeWidth - 30 - 50, 30)];
        _name.textColor = TextBlackColor;
        _name.font = FONT_BOLD(14);
        _name.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_name];
        
        _count = [[UILabel alloc] initWithFrame:CGRectMake(_name.right, 10, 50, 30)];
        _count.textColor = TextLightGrayColor;
        _count.font = FONT(12);
        _count.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_count];
        
        _line = [[UIView alloc] initWithFrame:CGRectMake(20, 49, SafeWidth - 30, 0.7)];
        _line.backgroundColor = LineGrayColor;
        [self addSubview:_line];
    }
    return self;
}

- (void)loadMusic:(NSString *)name count:(NSInteger)count {
    _name.text = NotNull(name);
    [_name sizeToFit];
    _name.height = 30;
    _name.width = MIN((SafeWidth - 30 - 50), _name.width);
    _count.text = StrFormat(@"(%@首)", @(count));
    _count.x = _name.right + 5;
}

@end
