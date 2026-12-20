//
//  TabSelectView.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "TabSelectView.h"

@interface TabSelectView ()
//基本属性
@property (nonatomic, copy) NSArray *titleArr;
@property (nonatomic, strong) NSMutableArray *btnArr;
@property (nonatomic, strong) UIView *line;
//可滑动属性
@property (nonatomic, assign) BOOL panFlag;
@property (nonatomic, assign) NSInteger itemCount;
@property (nonatomic, strong) UIScrollView *scrollView;

@property (nonatomic, assign) CGFloat btnRight;

@end

@implementation TabSelectView

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        self.btnArr = [NSMutableArray array];
        self.selectTextColor = TextBlackColor;
        self.unselectTextColor = COLOR(21, 21, 21);//TextGrayColor
        self.showBottomLine = YES;
    }
    return self;
}

- (void)showTitles:(NSArray *)arr selectIndex:(NSInteger)index {
    self.titleArr = arr;
    [self loadUIselectIndex:index];
}

- (void)showTitles:(NSArray *)arr selectIndex:(NSInteger)index withPanScreenItemCount:(NSInteger)itemCount {
    self.panFlag = YES;
    self.itemCount = itemCount;
    [self showTitles:arr selectIndex:index];
}

- (void)loadUIselectIndex:(NSInteger)index {
    [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    _scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, self.width, self.height)];
    _scrollView.showsHorizontalScrollIndicator = NO;
    [self addSubview:_scrollView];
    
    CGFloat itemWidth = (self.width - (_titleArr.count + 1)* ([self.type isEqualToString:@"order"] ? 7 : TopSpace))/_titleArr.count;
    if (self.panFlag) {
        itemWidth = (self.width - (_itemCount + 1)*TopSpace)/_itemCount + 5;
        _scrollView.contentSize = CGSizeMake(_titleArr.count*(itemWidth + TopSpace) + TopSpace, self.height);
    }
    
    if (self.showBottomLine) {
        _line = [[UIView alloc] initWithFrame:CGRectMake(TopSpace + (itemWidth - 40)/2 + index*(itemWidth + TopSpace), self.height - 4, 40, 4)];
        [_line showRadius:2];
        _line.backgroundColor = MainColor;
        [_scrollView addSubview:_line];
    }
    
    for (int i = 0; i < _titleArr.count; i++) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.tag = i;
        btn.frame = CGRectMake(([self.type isEqualToString:@"order"] ? 0 : TopSpace) + i*(itemWidth + ([self.type isEqualToString:@"order"] ? 7 : TopSpace)), 0, ([self.type isEqualToString:@"order"] && i == _titleArr.count - 1) ? itemWidth+12 : itemWidth, self.height);
        btn.titleLabel.font = i==index ? FONT_BOLD(14):FONT(14);
        [btn setTitle:_titleArr[i] forState:UIControlStateNormal];
        [btn setTitleColor:i==index ? self.selectTextColor : self.unselectTextColor forState:UIControlStateNormal];
        [btn addTarget:self action:@selector(clickClick:) forControlEvents:UIControlEventTouchUpInside];
        [_scrollView addSubview:btn];
        [self.btnArr addObject:btn];
        if ([self.type isEqualToString:@"home"]) {
            NSDictionary *dic = _dataArr[i];
            NSString *imageString = dic[@"uploadImgs"];
            if (imageString) {
                UIImageView *image = [[UIImageView alloc] initWithFrame:btn.bounds];
                image.height = image.height - 15;
                image.y = image.y;
                [image sd_setImageWithURL:URLEncode(imageString)];
                [btn addSubview:image];
                [btn setTitle:@"                " forState:UIControlStateNormal];
            }
        }
        [self lineFrameTransfer:self.btnArr[index]];
    }
}


- (void)clickClick:(UIButton *)btn {
    if (self.clickBlock) {
        self.clickBlock(btn.tag);
    }
    for (UIButton *tmpBtn in self.btnArr) {
        if (tmpBtn == btn) {
            [tmpBtn setTitleColor:self.selectTextColor forState:UIControlStateNormal];
            tmpBtn.titleLabel.font = FONT_BOLD(14);
            if (self.showBottomLine) {
                [UIView animateWithDuration:0.3 animations:^{
                    [self lineFrameTransfer:tmpBtn];
                }];
            }
        }else {
            [tmpBtn setTitleColor:self.unselectTextColor forState:UIControlStateNormal];
            tmpBtn.titleLabel.font = FONT(14);
        }
    }
}

- (void)setSelectIndex:(NSInteger)selectIndex {
    _selectIndex = selectIndex;
    for (UIButton *tmpBtn in self.btnArr) {
        if (tmpBtn.tag == _selectIndex) {
            [tmpBtn setTitleColor:self.selectTextColor forState:UIControlStateNormal];
            tmpBtn.titleLabel.font = FONT_BOLD(14);
            if (self.showBottomLine) {
                [UIView animateWithDuration:0.3 animations:^{
                    if (self.panFlag) {
                        CGFloat offsetX = self.selectIndex*self.width/self.itemCount;
                        if (offsetX > self.scrollView.contentSize.width - self.scrollView.width) {
                            offsetX = self.scrollView.contentSize.width - self.scrollView.width;
                        }
                        self.scrollView.contentOffset = CGPointMake(offsetX, 0);
                    }
                    [self lineFrameTransfer:tmpBtn];
                }];
            }
        }else {
            [tmpBtn setTitleColor:self.unselectTextColor forState:UIControlStateNormal];
            tmpBtn.titleLabel.font = FONT(14);
        }
    }
}

- (void)lineFrameTransfer:(UIButton *)btn {
    CGSize size = [Tools getSizeByString:btn.titleLabel.text fontValue:btn.titleLabel.font.pointSize maxSize:CGSizeMake(ScreenWidth, 20)];
    self.line.width = size.width;
    self.line.centerX = btn.centerX;
}

@end
