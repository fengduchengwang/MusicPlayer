//
//  PreviewImage.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "PreviewImage.h"
#import "PhotoBrowser.h"

@implementation PreviewImage

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        self.userInteractionEnabled = YES;
        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(imageTap:)]];
    }
    return self;
}

- (void)imageTap:(UITapGestureRecognizer *)tap {
    PhotoBrowser *browser = [[PhotoBrowser alloc] initWithImageUrls:self.imageList targetView:self.superview currentIndex:self.tag animated:NO];
    browser.fromBanner = YES;
    [browser show];
}

@end
