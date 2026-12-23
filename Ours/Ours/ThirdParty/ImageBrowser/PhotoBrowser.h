//
//  PhotoBrowser.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface PhotoBrowser : UIView <UIScrollViewDelegate>
@property(nonatomic, assign) BOOL fromBanner;
- (id)initWithImageUrls:(NSArray *)urlArray targetView:(UIView *)targetView currentIndex:(NSInteger)currentIndex;
- (id)initWithImageUrls:(NSArray *)urlArray targetView:(UIView *)targetView currentIndex:(NSInteger)currentIndex animated:(BOOL)animated;
- (void)show;
@end
