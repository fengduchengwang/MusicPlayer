//
//  PhotoBrowser.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "PhotoBrowser.h"
#import "PhotoBrowserImage.h"

@interface PhotoBrowser ()
@property(nonatomic, strong) UIScrollView *scrollView;
@property(nonatomic, assign) BOOL launchFinished;
@property(nonatomic, assign) BOOL animated;
@property (nonatomic, copy) NSArray *urlArray;
@property(nonatomic, assign) NSInteger currentIndex;
@property(nonatomic, strong) UIView *targetView;
@property(nonatomic, strong) UILabel *pageLabel;
@property(nonatomic, strong) NSString *type;

@end

@implementation PhotoBrowser

- (id)initWithImageUrls:(NSArray *)urlArray targetView:(UIView *)targetView currentIndex:(NSInteger)currentIndex animated:(BOOL)animated {
    self = [super initWithFrame:CGRectMake(0, 0, ScreenWidth, ScreenHeight)];
    if (self) {
        self.backgroundColor = UIColor.blackColor;
        self.urlArray = urlArray;
        self.targetView = targetView;
        self.currentIndex = currentIndex;
        self.animated = animated;
        [self loadUI];
    }
    return self;
}

- (id)initWithImageUrls:(NSArray *)urlArray targetView:(UIView *)targetView currentIndex:(NSInteger)currentIndex {
    self = [super initWithFrame:CGRectMake(0, 0, ScreenWidth, ScreenHeight)];
    if (self) {
        self.backgroundColor = UIColor.blackColor;
        self.urlArray = urlArray;
        self.targetView = targetView;
        self.currentIndex = currentIndex;
        self.animated = YES;
        [self loadUI];
    }
    return self;
}

- (void)loadUI {
    
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.delegate = self;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.pagingEnabled = YES;
    [self addSubview:self.scrollView];
    
    _pageLabel = [[UILabel alloc] initWithFrame:CGRectMake(self.width - 50 - LeftMargin, self.height - 70, 45, 20)];
    _pageLabel.text = StrFormat(@"%@/%@", @(_currentIndex + 1), @(_urlArray.count));
    _pageLabel.backgroundColor = COLORA(0, 0, 0, 0.3);
    _pageLabel.textColor = UIColor.whiteColor;
    _pageLabel.font = FONT(13);
    _pageLabel.textAlignment = NSTextAlignmentCenter;
    [_pageLabel showRadius:10];
    _pageLabel.hidden = self.type.length>0 ? YES : NO;
    [self addSubview:_pageLabel];
    
    for (NSInteger i = 0; i < self.urlArray.count; i++) {
        PhotoBrowserImage *imageView = [[PhotoBrowserImage alloc] init];
        if (i == self.currentIndex) {
            [imageView setImageWithUrl:URLEncode(self.urlArray[self.currentIndex]) placeholderImage:nil];
        }
        imageView.tag = i;
        imageView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction:)];
        
        UITapGestureRecognizer *doubleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(doubleTapAction:)];
        doubleTap.numberOfTapsRequired = 2;
        [tap requireGestureRecognizerToFail:doubleTap];
        
        UISwipeGestureRecognizer *swipe = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swipeAction:)];
        swipe.direction = UISwipeGestureRecognizerDirectionDown;
        [imageView addGestureRecognizer:swipe];
        
        swipe = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swipeAction:)];
        swipe.direction = UISwipeGestureRecognizerDirectionUp;
        [imageView addGestureRecognizer:swipe];
        
        [imageView addGestureRecognizer:tap];
        [imageView addGestureRecognizer:doubleTap];
        [self.scrollView addSubview:imageView];
    }
}

- (void)tapAction:(UIGestureRecognizer *)gesture {
    
    if (self.animated) {
        self.scrollView.hidden = YES;
        
        PhotoBrowserImage *currentImageView = (PhotoBrowserImage *)gesture.view;
        UIView *sourceView = _fromBanner ? self.targetView : self.targetView.subviews[currentImageView.tag];
        CGRect targetTemp = [self.targetView convertRect:sourceView.frame toView:self];
        
        UIImageView *tempView = [[UIImageView alloc] init];
        tempView.contentMode = sourceView.contentMode;
        tempView.clipsToBounds = YES;
        tempView.image = currentImageView.image;
        CGFloat height = (currentImageView.image.size.height/currentImageView.image.size.width)*self.bounds.size.width;
        
        if (!currentImageView.image) {
            height = self.bounds.size.height;
        }
        
        tempView.bounds = CGRectMake(0, 0, self.bounds.size.width, height);
        tempView.center = self.center;
        
        [self addSubview:tempView];
        [UIView animateWithDuration:0.3 animations:^{
            tempView.frame = targetTemp;
            self.backgroundColor = [UIColor clearColor];
        } completion:^(BOOL finished) {
            [self removeFromSuperview];
        }];
    }else {
        gesture.view.alpha = 0;
        [UIView animateWithDuration:0.1 animations:^{
            self.backgroundColor = [UIColor clearColor];
        } completion:^(BOOL finished) {
            [self removeFromSuperview];
        }];
    }
    
}

- (void)doubleTapAction:(UIGestureRecognizer *)gesture {
    PhotoBrowserImage *imageView = (PhotoBrowserImage *)gesture.view;
    CGFloat scale;
    if (imageView.isScaled) {
        scale = 1.0;
    } else {
        scale = 2.0;
    }
    
    PhotoBrowserImage *view = (PhotoBrowserImage *)gesture.view;
    [view doubleTapToZoomWithScale:scale];
}

- (void)swipeAction:(UISwipeGestureRecognizer *)gesture {
    if (gesture.direction == UISwipeGestureRecognizerDirectionDown || gesture.direction == UISwipeGestureRecognizerDirectionUp) {
        [self tapAction:gesture];
    }
}

- (void)launchAnimation {
    UIView *source = _fromBanner ? self.targetView : self.targetView.subviews[self.currentIndex];
    CGRect rect = [self.targetView convertRect:source.frame toView:self];

    UIImageView *tmpImageView = [[UIImageView alloc] init];
    tmpImageView.frame = rect;
    [tmpImageView sd_setImageWithURL:URLEncode(self.urlArray[self.currentIndex])];
    tmpImageView.contentMode = self.scrollView.subviews[self.currentIndex].contentMode;
    [self addSubview:tmpImageView];
    
    CGRect targetTemp = [self.scrollView.subviews[self.currentIndex] bounds];
    self.scrollView.hidden = YES;
    
    [UIView animateWithDuration:0.3 animations:^{
        tmpImageView.center = self.center;
        tmpImageView.bounds = CGRectMake(0, 0, targetTemp.size.width,targetTemp.size.height);
    } completion:^(BOOL finished) {
        self.launchFinished = YES;
        [tmpImageView removeFromSuperview];
        self.scrollView.hidden = NO;
    }];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    
    CGRect rect = self.bounds;
    rect.size.width += LeftMargin * 2;
    
    self.scrollView.bounds = rect;
    self.scrollView.center = self.center;
    
    CGFloat y = 0;
    CGFloat w = self.scrollView.frame.size.width - LeftMargin * 2;
    CGFloat h = self.scrollView.frame.size.height;
    
    [self.scrollView.subviews enumerateObjectsUsingBlock:^(PhotoBrowserImage *obj, NSUInteger idx, BOOL *stop) {
        CGFloat x = LeftMargin + idx * (LeftMargin * 2 + w);
        obj.frame = CGRectMake(x, y, w, h);
    }];
    
    self.scrollView.contentSize = CGSizeMake(self.scrollView.subviews.count * self.scrollView.frame.size.width, 0);
    self.scrollView.contentOffset = CGPointMake(self.currentIndex * self.scrollView.frame.size.width, 0);
    
    if (!self.launchFinished) {
        if (self.animated) {
            [self launchAnimation];
        }
    }
}

- (void)show {
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    [window addSubview:self];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    int index = (scrollView.contentOffset.x + self.scrollView.bounds.size.width * 0.5) / self.scrollView.bounds.size.width;
    
    CGFloat margin = 150;
    CGFloat x = scrollView.contentOffset.x;
    if ((x - index * self.bounds.size.width) > margin || (x - index * self.bounds.size.width) < - margin) {
        PhotoBrowserImage *imageView = self.scrollView.subviews[index];
        [UIView animateWithDuration:0.5 animations:^{
            imageView.transform = CGAffineTransformIdentity;
        } completion:^(BOOL finished) {
        }];
    }
    if (index < 0 || index >= self.urlArray.count) {
        return;
    }
    PhotoBrowserImage *imageView = self.scrollView.subviews[index];
    _currentIndex = index;
    [imageView sd_setImageWithURL:URLEncode(self.urlArray[self.currentIndex]) placeholderImage:nil];
    _pageLabel.text = StrFormat(@"%@/%@", @(_currentIndex + 1), @(_urlArray.count));
}

- (void)closeClick {
    [UIView animateWithDuration:0.1 animations:^{
        self.backgroundColor = [UIColor clearColor];
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

@end
