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
@property (nonatomic, copy) NSString *representedID;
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
    self.representedID = musicId;
    self.hidden = !musicId.length;
    self.singer.image = nil;
    if (!musicId.length) return;
    self.isAccessibilityElement = YES;
    self.accessibilityLabel = @"打开播放器";
    self.accessibilityTraits = UIAccessibilityTraitButton;
    kWeakself;
    [MusicManager loadCoverForID:musicId completion:^(UIImage *image) {
        if ([weakSelf.representedID isEqualToString:musicId]) weakSelf.singer.image = image;
    }];
}

- (BOOL)accessibilityActivate {
    [self suspendTap];
    return YES;
}

- (void)setPlayStatus:(BOOL)isPlaying {
    [_suspendImage.layer removeAnimationForKey:@"recordRotation"];
    if (isPlaying && !UIAccessibilityIsReduceMotionEnabled()) {
        _sticks.transform = CGAffineTransformMakeRotation(M_PI/8);
        CABasicAnimation *animation =  [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
        //默认是顺时针效果，若将fromValue和toValue的值互换，则为逆时针效果
        animation.fromValue = [NSNumber numberWithFloat:0.f];
        animation.toValue =  [NSNumber numberWithFloat: M_PI *2];
        animation.duration  = 3;
        animation.autoreverses = NO;
        animation.fillMode = kCAFillModeForwards;
        animation.repeatCount = MAXFLOAT;
        [_suspendImage.layer addAnimation:animation forKey:@"recordRotation"];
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
        if (self.positionChanged) self.positionChanged();
    }];
}

@end
