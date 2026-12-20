//
//  ImageItemCell.m
//  Ours
//
//  Created by hao on 2023/5/8.
//

#import "ImageItemCell.h"
#import "TZImagePickerController.h"

@interface ImageItemCell ()
@property (nonatomic, strong) UIImageView *play;
@property (nonatomic, strong) UILabel *name;
@property (nonatomic, strong) UILabel *time;
@end

@implementation ImageItemCell

- (id)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        [self loadUI];
    }
    return self;
}

- (void)loadUI {
    _image = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, ItemCellWidth, ItemCellWidth)];
    _image.backgroundColor = BGColor;
    _image.contentMode = UIViewContentModeScaleAspectFill;
    [_image showRadius:8];
    [self.contentView addSubview:_image];
    [self showRadius:8];
    
    _play = [[UIImageView alloc] initWithFrame:CGRectMake(_image.width/2 - 15, _image.height/2 - 15, 30, 30)];
    _play.image = ImageWithName(@"ic_play_graybg");
    [_image addSubview:_play];
    
    _name = [[UILabel alloc] initWithFrame:CGRectMake(0, (int)ItemCellWidth, (int)ItemCellWidth, 30)];
    _name.textColor = TextBlackColor;
    _name.font = FONT(12);
    _name.textAlignment = NSTextAlignmentCenter;
    [self.contentView addSubview:_name];
    
    _time = [[UILabel alloc] initWithFrame:CGRectMake(0, (int)ItemCellWidth + 25, (int)ItemCellWidth, 20)];
    _time.textColor = TextLightGrayColor;
    _time.font = FONT(10);
    _time.textAlignment = NSTextAlignmentCenter;
    [self.contentView addSubview:_time];
}

- (void)loadImage:(NSString *)fileName path:(NSString *)path {
    NSString *filePath = StrFormat(@"%@%@", path, fileName);
    if ([path isEqualToString:App.imagePath]) {
        _play.hidden = YES;
        _image.image = [UIImage imageWithContentsOfFile:filePath];
        [self updateAudioPlaybackAppearance:NO playing:NO isAudioList:NO];
    }else if ([path isEqualToString:App.videoPath]) {
        _play.hidden = NO;
        NSURL *url = [NSURL fileURLWithPath:filePath];
        _image.image = [[TZImageManager manager] getImageWithVideoURL:url];
        [self updateAudioPlaybackAppearance:NO playing:NO isAudioList:NO];
    }else if ([path isEqualToString:App.audioPath]) {
        _play.hidden = NO;
        _image.image = nil;
        [self updateAudioPlaybackAppearance:NO playing:NO isAudioList:YES];
    }
    NSString *tmpName = [CacheManager objectForKey:NotNull([self transPath:fileName])];
    if (tmpName.length > 0) {
        _name.text = tmpName;
    }else {
        _name.text = [self transPath:fileName];
    }
    _time.text = [Tools stringWithTime:[fileName integerValue] formatter:@"yyyy MM/dd"];
}

- (NSString *)transPath:(NSString *)path {
    NSArray *arr = [path componentsSeparatedByString:@"."];
    if (arr.count > 0) {
        return arr[0];
    }
    return path;
}

- (void)updateAudioPlaybackAppearance:(BOOL)isCurrent playing:(BOOL)playing isAudioList:(BOOL)isAudioList {
    if (!isAudioList) {
        self.layer.borderWidth = 0;
        self.layer.borderColor = nil;
        self.backgroundColor = UIColor.whiteColor;
        _image.backgroundColor = BGColor;
        _name.textColor = TextBlackColor;
        _name.font = FONT(12);
        return;
    }
    _play.hidden = NO;
    if (playing) {
        self.layer.borderWidth = 2;
        self.layer.borderColor = MainColor.CGColor;
        self.backgroundColor = COLORA(0, 153, 255, 0.08);
        _image.backgroundColor = COLORA(0, 153, 255, 0.15);
        _play.image = ImageWithName(@"ic_play_status_normal");
        _name.textColor = MainColor;
        _name.font = FONT_BOLD(12);
    } else if (isCurrent) {
        self.layer.borderWidth = 1;
        self.layer.borderColor = COLORA(0, 153, 255, 0.5).CGColor;
        self.backgroundColor = UIColor.whiteColor;
        _image.backgroundColor = BGColor;
        _play.image = ImageWithName(@"ic_play_graybg");
        _name.textColor = MainColor;
        _name.font = FONT(12);
    } else {
        self.layer.borderWidth = 0;
        self.layer.borderColor = nil;
        self.backgroundColor = UIColor.whiteColor;
        _image.backgroundColor = BGColor;
        _play.image = ImageWithName(@"ic_play_graybg");
        _name.textColor = TextBlackColor;
        _name.font = FONT(12);
    }
}

@end
