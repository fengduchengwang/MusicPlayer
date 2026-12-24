//
//  AddLrcCell.m
//  Ours
//
//  Created by hao on 2023/4/4.
//

#import "AddLrcCell.h"
#import "MusicModel.h"

@interface AddLrcCell ()

@property (nonatomic, strong) UILabel *name;
@property (nonatomic, strong) UILabel *singer;
@property (nonatomic, strong) UIButton *selecttion;

+ (instancetype)musicCellWithTableView:(UITableView *)tableView;
@end

@implementation AddLrcCell

+ (instancetype)musicCellWithTableView:(UITableView *)tableView {
    AddLrcCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AddLrcCell"];
    if (cell == nil) {
        cell = [[AddLrcCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"AddLrcCell"];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return cell;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:@"MusicCell"]) {
        _name = [[UILabel alloc] initWithFrame:CGRectMake(20, 10, SafeWidth, 30)];
        _name.textColor = TextBlackColor;
        _name.font = FONT_BOLD(15);
        _name.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_name];
        
        _singer = [[UILabel alloc] initWithFrame:CGRectMake(20, 40, SafeWidth, 20)];
        _singer.textColor = TextBlackColor;
        _singer.font = FONT(12);
        _singer.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_singer];
        
        _selecttion = [UIButton buttonWithType:UIButtonTypeCustom];
        _selecttion.userInteractionEnabled = NO;
        _selecttion.frame = CGRectMake(ScreenWidth - 45, 20, 30, 30);
        [_selecttion setImage:ImageWithName(@"ic_msg_unselected") forState:UIControlStateNormal];
        [_selecttion setImage:ImageWithName(@"ic_msg_selected") forState:UIControlStateSelected];
        [self addSubview:_selecttion];
    }
    return self;
}

- (void)loadMusic:(NSString *)musicid select:(BOOL)select {
    _selecttion.selected = select;
    MusicModel *music = [MusicManager getMusicWithId:musicid];
    _name.text = NotNull(music.name);
    _singer.text = NotNull(music.singer);
}


@end
