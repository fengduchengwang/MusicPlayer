//
//  PhotoBrowserImage.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface PhotoBrowserImage : UIImageView
@property(nonatomic, assign) BOOL isScaled;

- (void)setImageWithUrl:(NSURL *)url placeholderImage:(UIImage *)placeholder;
- (void)doubleTapToZoomWithScale:(CGFloat)scale;
@end
