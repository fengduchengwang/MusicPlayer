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
        [self addSubview:_image];
        
        _name = [[UILabel alloc] initWithFrame:CGRectMake(_image.right + 10, 8, SafeWidth - _image.right - 10, 30)];
        _name.textColor = TextBlackColor;
        _name.font = FONT_BOLD(15);
        _name.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_name];
        
        if (![reuseIdentifier isEqualToString:@"Like"]) {
            _like = [[UIImageView alloc] initWithFrame:CGRectMake(0, 17, 12, 12)];
            _like.image = ImageWithName(@"ic_list_like");
            _like.alpha = 0.6;
            _like.hidden = YES;
            [self addSubview:_like];
        }
        
        _singer = [[UILabel alloc] initWithFrame:CGRectMake(_image.right + 10, 38, SafeWidth - _image.right - 10, 20)];
        _singer.textColor = TextBlackColor;
        _singer.font = FONT(12);
        _singer.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_singer];
        
        _animation = [[SDAnimatedImageView alloc] initWithFrame:CGRectMake(ScreenWidth - 96 - LeftMargin, 15, 96, 40)];
        _animation.image = [SDAnimatedImage imageNamed:@"gif_voice_record"];
        _animation.animationRepeatCount = MAXFLOAT;
        _animation.autoPlayAnimatedImage = NO;
        _animation.player.playbackRate = 2.5;
        [_animation showShadow:MainColor];
        _animation.hidden = YES;
        [self addSubview:_animation];
    }
    return self;
}

- (void)loadMusic:(NSString *)musicid {
    MusicModel *music = [MusicManager getMusicWithId:musicid];
    _name.text = NotNull(music.name);
    _singer.text = music.singer ?: @"未知";
    //    if ([music.name containsString:@" - "] && (music.singer.length == 0)) {
    //        NSArray *arr = [music.name componentsSeparatedByString:@" - "];
    //        if (arr.count == 2) {
    //            music.name = arr[0];
    //            music.singer = arr[1];
    //            [CacheManager saveObject:music forKey:music.idStr];
    //        }
    //    }
    NSString *from = PlayVC.from;
    if ([music.idStr isEqualToString:PlayVC.playingMusic] && [self.reuseIdentifier isEqualToString:from]) {
        _name.font = FONT_BOLD(18);
        _name.textColor = MainColor;
        _singer.textColor = MainColor;
        [_animation.player startPlaying];
        _animation.hidden = NO;
    }else{
        _name.font = FONT_BOLD(15);
        _name.textColor = TextBlackColor;
        _singer.textColor = TextBlackColor;
        [_animation.player stopPlaying];
        _animation.hidden = YES;
    }
    [_name sizeToFit];
    _name.height = 30;
    if ([MusicManager musicIsLike:musicid]) {
        _like.x = _name.right + 2;
        _like.hidden = NO;
    }else {
        _like.hidden = YES;
    }
    NSURL *url = [NSURL fileURLWithPath:StrFormat(@"%@%@", App.musicPath, music.filename)];
    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url options:nil];
    NSArray * formatArray =  [asset availableMetadataFormats];
    NSString *format = formatArray.firstObject;
    NSArray *metaDataArray = [asset metadataForFormat:format];
    for (AVMutableMetadataItem *item in metaDataArray) {
        if ([item.commonKey isEqualToString:@"artwork"]) {//封面
            self.image.image = [UIImage imageWithData:(NSData *)item.value];
            return;
        }
    }
    NSString *imageId = StrFormat(@"SingerName%@", music.singer);
//    DLog(@"========key = %@", imageId);
    UIImage *image = [CacheManager objectForKey:imageId];
    if (image) {
        self.image.image = image;
        return;
    }
    NSString *path = StrFormat(@"http://music.163.com/api/search/get/web?s=%@&type=100", NotNull(music.singer));
    kWeakself;
    [Network getWithPath:path params:nil success:^(ResponseModel *responseDataModel) {
        NSArray *arr = responseDataModel.dataDic[@"result"][@"artists"];
        if (arr > 0) {
            NSString *urlString = arr[0][@"picUrl"];
            if ([Tools isBlankString:urlString]) {
                return;
            }
            [weakSelf.image sd_setImageWithURL:[NSURL URLWithString:urlString] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                UIImage *saveImage = [UIImage imageWithData:UIImageJPEGRepresentation(image, 0.1)];
                [CacheManager saveObject:saveImage forKey:imageId];
            }];
        }
    } failure:^(NSError *error) {
    }];
}

@end
