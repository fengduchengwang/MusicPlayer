//
//  HeaderView.m
//  Ours
//
//  Created by hao on 2023/4/23.
//

#import "HeaderView.h"

@implementation HeaderView

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self loadUI];
    }
    return self;
}

- (void)loadUI {
    [self showRadius:self.height/2];
    [self headerUpdate];
    self.userInteractionEnabled = YES;
    [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapGesture:)]];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(headerUpdate) name:@"UserInfoUpdate" object:nil];
}

- (void)headerUpdate {
    UIImage *image = [CacheManager objectForKey:@"UserHeaderImage"];
    if (image) {
        self.image = image;
    }else {
        self.image = ImageWithName(@"header");
    }
}

- (void)tapGesture:(UIPanGestureRecognizer *)gesture {
    [self broken];
}

@end
