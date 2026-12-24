//
//  MusicListCell.m
//  ZYMusicPlayer
//
//  Created by 王志盼 on 15/10/25.
//  Copyright © 2015年 王志盼. All rights reserved.
//

#import "MusicListCell.h"
#import "MusicModel.h"
#import "PlayerVC.h"

@interface MusicListCell ()

@property (nonatomic, copy) NSString *representedID;
@property (nonatomic, strong) UIImageView *image;
@property (nonatomic, strong) UILabel *name;
@property (nonatomic, strong) UILabel *singer;
@property (nonatomic, strong) UIImageView *like;
@property (nonatomic, strong) SDAnimatedImageView *animation;

@end

@implementation MusicListCell

+ (instancetype)musicCellWithTableView:(UITableView *)tableView cellId:(NSString *)cellId {
    MusicListCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (cell == nil) {
        cell = [[MusicListCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return cell;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        _image = [[UIImageView alloc] initWithFrame:CGRectMake(LeftMargin, 15, 40, 40)];
        _image.contentMode = UIViewContentModeScaleAspectFill;
        [_image showRadius:_image.width/2];
        _image.alpha = 0.8;
        _image.layer.borderWidth = 1;
        _image.layer.borderColor = UIColor.cyanColor.CGColor;
        [self.contentView addSubview:_image];
        
        _name = [[UILabel alloc] initWithFrame:CGRectMake(_image.right + 10, 8, SafeWidth - _image.right - 10, 30)];
        _name.textColor = TextBlackColor;
        _name.font = FONT_BOLD(15);
        _name.textAlignment = NSTextAlignmentLeft;
        [self.contentView addSubview:_name];
        
        if (![reuseIdentifier isEqualToString:@"Like"]) {
            _like = [[UIImageView alloc] initWithFrame:CGRectMake(0, 17, 12, 12)];
            _like.image = ImageWithName(@"ic_list_like");
            _like.alpha = 0.6;
            _like.hidden = YES;
            [self.contentView addSubview:_like];
        }
        
        _singer = [[UILabel alloc] initWithFrame:CGRectMake(_image.right + 10, 38, SafeWidth - _image.right - 10, 20)];
        _singer.textColor = TextBlackColor;
        _singer.font = FONT(12);
        _singer.textAlignment = NSTextAlignmentLeft;
        [self.contentView addSubview:_singer];
        
        _animation = [[SDAnimatedImageView alloc] initWithFrame:CGRectMake(ScreenWidth - 96 - LeftMargin, 15, 96, 40)];
        _animation.image = [SDAnimatedImage imageNamed:@"gif_voice_record"];
        _animation.autoPlayAnimatedImage = NO;
        _animation.userInteractionEnabled = NO;
        [_animation showShadow:MainColor];
        _animation.hidden = YES;
        [self.contentView addSubview:_animation];
    }
    return self;
}

- (void)prepareForReuse {
    [super prepareForReuse];
    self.representedID = nil;
    self.image.image = nil;
    [self.animation stopAnimating];
}

- (void)loadMusic:(NSString *)musicID {
    self.representedID = musicID;
    MusicModel *music = [MusicManager getMusicWithId:musicID];
    _name.text = music.name.length ? music.name : @"歌曲信息不可用";
    _singer.text = music.singer.length ? music.singer : @"未知歌手";
    BOOL current = [musicID isEqualToString:PlayVC.playingMusic] && [self.reuseIdentifier isEqualToString:PlayVC.from];
    _name.font = FONT_BOLD(current ? 18 : 15);
    _name.textColor = _singer.textColor = current ? MainColor : TextBlackColor;
    _animation.hidden = !current || !PlayVC.isPlaying || UIAccessibilityIsReduceMotionEnabled();
    if (_animation.hidden) [_animation stopAnimating];
    else [_animation startAnimating];
    BOOL liked = _like && [MusicManager musicIsLike:musicID];
    _like.hidden = !liked;
    CGFloat right = (_animation.hidden ? ScreenWidth : _animation.x) - LeftMargin;
    _name.width = MIN([_name sizeThatFits:CGSizeMake(CGFLOAT_MAX, 30)].width + 1,
                      MAX(0, right - _name.x - (liked ? 16 : 0)));
    _singer.width = MAX(0, right - _singer.x);
    _like.x = _name.right + 3;
    self.accessibilityLabel = [NSString stringWithFormat:@"%@，%@%@%@", _name.text, _singer.text,
                               liked ? @"，已收藏" : @"", current ? (PlayVC.isPlaying ? @"，正在播放" : @"，已暂停") : @""];
    _image.image = ImageWithName(@"circle");
    kWeakself;
    [MusicManager loadCoverForID:musicID completion:^(UIImage *image) {
        if (image && [weakSelf.representedID isEqualToString:musicID]) weakSelf.image.image = image;
    }];
}

@end
