//
//  FunctionView.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "FunctionView.h"

#define MaxCount 5

@interface FunctionView ()

@property (nonatomic, strong) NSMutableArray *dataArr;

@end

@implementation FunctionView

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
    }
    return self;
}

- (void)loadRouteData:(NSMutableArray *)arr {
    self.dataArr = arr;
    CGFloat width = self.width/(arr.count > MaxCount ? MaxCount : arr.count);
    CGFloat height = self.height;
    [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    for (int i = 0; i < (arr.count > MaxCount ? MaxCount : arr.count); i++) {
        RouteModel *model = arr[i];        
        UIButton *item = [UIButton buttonWithType:UIButtonTypeCustom];
        item.frame = CGRectMake(i*width, 0, width, height);
        item.tag = i;
        [item addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:item];
        
        UIImageView *image = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 36, 36)];
        image.center = CGPointMake(width/2, height/2 - 15);
        [image sd_setImageWithURL:URLEncode(model.url) placeholderImage:ImageWithName(@"app_icon")];
        [item addSubview:image];
        
        if (model.marks.length > 0) {
            UILabel *mark = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 16, 16)];
            mark.backgroundColor = UIColor.whiteColor;
            mark.text = model.marks;
            mark.textColor = MainColor;
            mark.layer.borderColor = MainColor.CGColor;
            mark.layer.borderWidth = 1;
            mark.layer.cornerRadius = 8;
            mark.layer.masksToBounds = YES;
            
            mark.font = FONT(10);
            mark.textAlignment = NSTextAlignmentCenter;
            [mark sizeToFit];
            mark.frame = CGRectMake(0, 0, mark.width + 4, mark.height + 4);
            if (mark.width < 16) {
                mark.width = 16;
            }else {
                mark.width = mark.width + 4;
            }
            mark.center = CGPointMake(image.right, image.y);
            [item addSubview:mark];
        }
        
        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, image.bottom + 5, width, 20)];
        title.text = model.iconName;
        title.textColor = COLOR(0, 0, 0);
        title.font = FONT(12);
        title.textAlignment = NSTextAlignmentCenter;
        [item addSubview:title];
    }
}

- (void)btnClick:(UIButton *)btn {
    if (self.clickBlock) {
        self.clickBlock(self.dataArr[btn.tag]);
    }
}

@end
