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
        [self.contentView addSubview:_index];
        
        _name = [[UILabel alloc] initWithFrame:CGRectMake(LeftMargin + 30, 10, SafeWidth - 30 - 30, 30)];
        _name.textColor = TextBlackColor;
        _name.font = FONT_BOLD(15);
        _name.textAlignment = NSTextAlignmentLeft;
        [self.contentView addSubview:_name];
        
        _singer = [[UILabel alloc] initWithFrame:CGRectMake(LeftMargin + 30, 40, SafeWidth - 30 - 30, 20)];
        _singer.textColor = TextBlackColor;
        _singer.font = FONT(12);
        _singer.textAlignment = NSTextAlignmentLeft;
        [self.contentView addSubview:_singer];
        
        _download = [[UIImageView alloc] initWithFrame:CGRectMake(ScreenWidth - LeftMargin - 30, 20, 30, 30)];
        _download.image = ImageWithName(@"ic_download");
        [self.contentView addSubview:_download];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat right = CGRectGetWidth(self.contentView.bounds) - LeftMargin;
    _download.frame = CGRectMake(right - 30, 20, 30, 30);
    _name.width = _singer.width = MAX(0, right - 38 - _name.x);
}

static NSString *displayText(id value) {
    if (![value isKindOfClass:NSString.class]) return @"";
    NSString *text = [value stringByReplacingOccurrencesOfString:@"&nbsp;" withString:@" "];
    text = [text stringByReplacingOccurrencesOfString:@"&amp;" withString:@"&"];
    return [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
}

- (void)loadMusic:(NSDictionary *)dic index:(NSInteger)index {
    _index.text = StrFormat(@"%@.", @(index + 1));
    _name.text = displayText(dic[@"name"]);
    NSArray *artists = dic[@"artists"] ?: dic[@"ar"];
    NSDictionary *first = [artists isKindOfClass:NSArray.class] ? artists.firstObject : nil;
    _singer.text = [first isKindOfClass:NSDictionary.class] ? displayText(first[@"name"]) : @"";
}

- (void)loadDogMusic:(NSDictionary *)dic index:(NSInteger)index {
    _index.text = StrFormat(@"%@.", @(index + 1));
    _name.text = displayText(dic[@"SONGNAME"]);
    NSString *artist = displayText(dic[@"ARTIST"]);
    _singer.text = artist.length ? artist : displayText(dic[@"AARTIST"]);
}

@end
