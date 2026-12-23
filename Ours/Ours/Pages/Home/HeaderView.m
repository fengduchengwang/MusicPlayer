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
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressGesture:)];
    longPress.minimumPressDuration = 3;
    [self addGestureRecognizer:longPress];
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

- (void)longPressGesture:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:@"彩蛋之打乱歌单" message:@"将对所有歌曲重新随机排序" preferredStyle:UIAlertControllerStyleActionSheet];
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            NSLog(@"取消");
        }];
        UIAlertAction *edit = [UIAlertAction actionWithTitle:@"打乱歌单" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [MusicManager randomAllMusics];
        }];
        [alertVC addAction:cancel];
        [alertVC addAction:edit];
        [VC presentViewController:alertVC animated:YES completion:nil];
    }
}

@end
