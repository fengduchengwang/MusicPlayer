//
//  SearchCell.m
//  Ours
//
//  Created by hao on 2023/4/20.
//

#import "SearchCell.h"

@interface SearchCell ()

@property (nonatomic, strong) UILabel *index;
@property (nonatomic, strong) UILabel *name;
@property (nonatomic, strong) UILabel *singer;
@property (nonatomic, strong) UIImageView *download;

@end

@implementation SearchCell

+ (instancetype)musicCellWithTableView:(UITableView *)tableView cellId:(NSString *)cellId {
    SearchCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (cell == nil) {
        cell = [[SearchCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return cell;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        _index = [[UILabel alloc] initWithFrame:CGRectMake(LeftMargin, 10, 30, 30)];
        _index.textColor = TextBlackColor;
        _index.font = FONT(15);
        _index.textAlignment = NSTextAlignmentCenter;
        [self addSubview:_index];
        
        _name = [[UILabel alloc] initWithFrame:CGRectMake(LeftMargin + 30, 10, SafeWidth - 30 - 30, 30)];
        _name.textColor = TextBlackColor;
        _name.font = FONT_BOLD(15);
        _name.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_name];
        
        _singer = [[UILabel alloc] initWithFrame:CGRectMake(LeftMargin + 30, 40, SafeWidth - 30 - 30, 20)];
        _singer.textColor = TextBlackColor;
        _singer.font = FONT(12);
        _singer.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_singer];
        
        _download = [[UIImageView alloc] initWithFrame:CGRectMake(ScreenWidth - LeftMargin - 30, 20, 30, 30)];
        _download.image = ImageWithName(@"ic_download");
        [self addSubview:_download];
    }
    return self;
}

- (void)loadMusic:(NSDictionary *)dic index:(NSInteger)index {
    _index.text = StrFormat(@"%@.", @(index + 1));
    _name.text = NotNull(dic[@"name"]);
    NSArray *artists = dic[@"artists"];
    _singer.text = @"";
    if ([artists isKindOfClass:NSArray.class] && [artists.firstObject isKindOfClass:NSDictionary.class]) {
        NSDictionary *artDic = artists[0];
        _singer.text = NotNull(artDic[@"name"]);
    }
}

- (void)loadDogMusic:(NSDictionary *)dic index:(NSInteger)index {
    _index.text = StrFormat(@"%@.", @(index + 1));
    _name.text = NotNull(dic[@"SONGNAME"]);
    _singer.text = NotNull(dic[@"AARTIST"]);
}

@end
