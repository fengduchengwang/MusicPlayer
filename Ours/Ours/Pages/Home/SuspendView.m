//
//  SuspendView.m
//  Ours
//
//  Created by hao on 2023/4/4.
//

#import "SuspendView.h"

@interface SuspendView ()
@property (nonatomic, strong) UIImageView *suspendImage;
@property (nonatomic, strong) UIImageView *singer;
@property (nonatomic, strong) UIImageView *sticks;
@property (nonatomic, assign) CGPoint startPoint;
@end

@implementation SuspendView

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = ClearColor;
        [self loadUI];
    }
    return self;
}

- (void)setPlaySinger:(NSString *)musicId {
    MusicModel *music = [MusicManager getMusicWithId:musicId];
    NSURL *url = [NSURL fileURLWithPath:StrFormat(@"%@%@", App.musicPath, music.filename)];
    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url options:nil];
    NSArray * formatArray =  [asset availableMetadataFormats];
    NSString *format = formatArray.firstObject;
    NSArray *metaDataArray = [asset metadataForFormat:format];
    for (AVMutableMetadataItem *item in metaDataArray) {
        if ([item.commonKey isEqualToString:@"artwork"]) {//封面
            self.singer.image = [UIImage imageWithData:(NSData *)item.value];
            return;
        }
    }
    NSString *imageId = StrFormat(@"SingerName%@", music.singer);
    UIImage *image = [CacheManager objectForKey:imageId];
    if (image) {
        self.singer.image = image;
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
            [weakSelf.singer sd_setImageWithURL:[NSURL URLWithString:urlString] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                UIImage *saveImage = [UIImage imageWithData:UIImageJPEGRepresentation(image, 0.1)];
                [CacheManager saveObject:saveImage forKey:imageId];
            }];
            
        }
    } failure:^(NSError *error) {
    }];
}

- (void)setPlayStatus:(BOOL)isPlaying {
    if (isPlaying) {
        _sticks.transform = CGAffineTransformMakeRotation(M_PI/8);
        CABasicAnimation *animation =  [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
        //默认是顺时针效果，若将fromValue和toValue的值互换，则为逆时针效果
        animation.fromValue = [NSNumber numberWithFloat:0.f];
        animation.toValue =  [NSNumber numberWithFloat: M_PI *2];
        animation.duration  = 3;
        animation.autoreverses = NO;
        animation.fillMode = kCAFillModeForwards;
        animation.repeatCount = MAXFLOAT;
        [_suspendImage.layer addAnimation:animation forKey:nil];
    }else {
        _sticks.transform = CGAffineTransformMakeRotation(0);
    }
}

- (void)loadUI {
    [self showShadow:UIColor.lightGrayColor radius:5];
    self.layer.shadowOffset = CGSizeMake(-2, -2);
    
    _suspendImage = [[UIImageView alloc] initWithFrame:CGRectMake(20, 20, 80, 80)];
    _suspendImage.image = ImageWithName(@"circle");
    _suspendImage.userInteractionEnabled = YES;
    _suspendImage.contentMode = UIViewContentModeScaleAspectFill;
    [_suspendImage addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(suspendTap)]];
    [self addSubview:_suspendImage];
    
    _singer = [[UIImageView alloc] initWithFrame:CGRectMake(20, 20, 40, 40)];
    _singer.contentMode = UIViewContentModeScaleAspectFill;
    [_singer showRadius:20];
    _singer.layer.borderColor = MainColor.CGColor;
    _singer.layer.borderWidth = 1;
    [_suspendImage addSubview:_singer];
    
    _sticks = [[UIImageView alloc] initWithFrame:CGRectMake(self.width - 30, 10, 30, 90)];
    _sticks.image = ImageWithName(@"stick");
    _sticks.userInteractionEnabled = YES;
    _sticks.contentMode = UIViewContentModeScaleAspectFill;
    [_sticks addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(suspendTap)]];
    [_sticks showShadow:UIColor.darkGrayColor radius:3];
    [_sticks.layer setAnchorPoint:CGPointMake(0.62, 0.12)];
    _sticks.frame = CGRectMake(self.width - 30, 10, 30, 90);
    _sticks.transform = CGAffineTransformMakeRotation(M_PI/8);
    [self addSubview:_sticks];
}

- (void)suspendTap {
    if (self.clickBlock) {
        self.clickBlock();
    }
}

- (void)closeTap {
    CGFloat offsetX = self.width*2;
    if (self.x > [self superview].width/2.0) {
        offsetX = -offsetX;
    }
    [UIView animateWithDuration:0.5 animations:^{
        self.x = self.x - offsetX;
    }completion:^(BOOL finished) {
        self.hidden = YES;
    }];
}

- (void)touchesBegan:(NSSet*)touches withEvent:(UIEvent*)event {
    CGPoint point = [[touches anyObject] locationInView:self];
    _startPoint = point;
    [[self superview] bringSubviewToFront:self];
}

- (void)touchesMoved:(NSSet*)touches withEvent:(UIEvent*)event {
    CGPoint point = [[touches anyObject] locationInView:self];
    CGPoint newcenter = CGPointMake(self.center.x + point.x - _startPoint.x, self.center.y + point.y - _startPoint.y);
    float halfX = CGRectGetMidX(self.bounds);
    float halfY = CGRectGetMidY(self.bounds);
    newcenter.x = MAX(halfX, newcenter.x);
    newcenter.x = MIN(self.superview.bounds.size.width - halfX, newcenter.x);
    newcenter.y = MAX(halfY, newcenter.y);
    newcenter.y = MIN(self.superview.bounds.size.height - halfY, newcenter.y);
    self.center = newcenter;
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    CGFloat maxY = ScreenHeight - 120 - TabBarHeight - 20;
    [UIView animateWithDuration:0.2 animations:^{
        if (self.y <= StatusBarHeight) {
            self.y = StatusBarHeight;
        }else if (self.y > maxY) {
            self.y = maxY;
        }
        self.x = [self superview].width - self.width;
    }];
}

@end
