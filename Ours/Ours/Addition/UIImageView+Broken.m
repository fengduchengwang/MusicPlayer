//
//  UIImageView+Broken.m
//  Ours
//
//  Created by hao on 2023/4/23.
//

#import "UIImageView+Broken.h"

const static NSInteger cellCount = 10;

static NSMutableArray<CALayer *> *booms;

@implementation UIImageView (Broken)

+ (void)load {
    booms = [NSMutableArray<CALayer *> array];
}

- (void)broken{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 0), dispatch_get_main_queue(), ^{
        [self boom];
    });
}

- (void)boom {
    for(CALayer *cell in booms){
        [cell removeFromSuperlayer];
    }
    [booms removeAllObjects];
    for(int i = 0 ; i < cellCount ; i++){
        for(int j = 0 ; j < cellCount ; j++){
            CGFloat pWidth = MIN(self.frame.size.width, self.frame.size.height)/cellCount;
            CALayer *cell = [CALayer layer];
            cell.backgroundColor = [self colorFromPoint:CGPointMake(3*i, 3*j)].CGColor;//@3x机型*3
//            boomCell.cornerRadius = pWidth/2;
            cell.frame = CGRectMake(i*pWidth, j*pWidth, pWidth, pWidth);
            [self.layer.superlayer addSublayer:cell];
            [booms addObject:cell];
            CAAnimationGroup *animationGroup = [CAAnimationGroup animation];
            CAKeyframeAnimation *keyframeAnimation = [CAKeyframeAnimation animationWithKeyPath:@"position"];
            keyframeAnimation.path = [self makeRandomPath:cell].CGPath;
            keyframeAnimation.fillMode = kCAFillModeForwards;
            keyframeAnimation.timingFunction =  [CAMediaTimingFunction functionWithName: kCAMediaTimingFunctionEaseOut];
            keyframeAnimation.duration = (random()%10) * 0.05 + 0.3;
            CABasicAnimation *scale = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
            scale.toValue = @([self makeScaleValue]);
            scale.duration = keyframeAnimation.duration;
            scale.removedOnCompletion = NO;
            scale.fillMode = kCAFillModeForwards;
            CABasicAnimation *opacity = [CABasicAnimation animationWithKeyPath:@"opacity"];
            opacity.fromValue = @1;
            opacity.toValue = @0;
            opacity.duration = keyframeAnimation.duration;
            opacity.removedOnCompletion = NO;
            opacity.fillMode = kCAFillModeForwards;
            opacity.timingFunction =  [CAMediaTimingFunction functionWithName: kCAMediaTimingFunctionEaseOut];
            animationGroup.duration = keyframeAnimation.duration;
            animationGroup.removedOnCompletion = NO;
            animationGroup.fillMode = kCAFillModeForwards;
            animationGroup.animations = @[keyframeAnimation, scale, opacity];
            animationGroup.delegate = self;
            [cell addAnimation:animationGroup forKey:@"moveAnimation"];
        }
    }
    [self scaleAnimations];
}

- (UIBezierPath *)makeRandomPath:(CALayer *)alayer {
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:self.layer.position];
    CGFloat left = -self.layer.frame.size.width * 1.3;
    CGFloat maxOffset = 2 * fabs(left);
    CGFloat randomNumber = random()%101;
    CGFloat endPointX = self.layer.position.x + left + (randomNumber/100) * maxOffset;
    CGFloat controlPointOffSetX = self.layer.position.x + (endPointX-self.layer.position.x)/2;
    CGFloat controlPointOffSetY = self.layer.position.y - 0.2 * self.layer.frame.size.height - random()%(int)(1.2 * self.layer.frame.size.height);
    CGFloat endPointY = self.layer.position.y + self.layer.frame.size.height/2 +random()%(int)(self.layer.frame.size.height/2);
    [path addQuadCurveToPoint:CGPointMake(endPointX, endPointY) controlPoint:CGPointMake(controlPointOffSetX, controlPointOffSetY)];
    return path;
}

- (void)scaleAnimations {
    CAKeyframeAnimation *scale = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale"];
    scale.values = @[@(0.1),@(1.3),@(0.8),@(1.1),@(1.0)];
    scale.calculationMode = kCAAnimationLinear;
    CAAnimationGroup *animationGroup = [CAAnimationGroup animation];
    animationGroup.animations = @[scale];
    animationGroup.duration = 0.5;
    [self.layer addAnimation:animationGroup forKey:nil];
    [Tools shake];
}

- (CGFloat)makeScaleValue {
    return 1 - 0.7 * (random()%101 - 50)/50;
}

- (UIColor *)colorFromPoint:(CGPoint)point {
    // 判断点是否超出图像范围
    if (!CGRectContainsPoint(CGRectMake(0, 0, self.size.width, self.size.height), point)) return nil;
    
    // 将像素绘制到一个1×1像素字节数组和位图上下文。
    NSInteger pointX = trunc(point.x);
    NSInteger pointY = trunc(point.y);
    CGImageRef cgImage = self.image.CGImage;
    CGFloat width = self.size.width;
    CGFloat height = self.size.height;
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    int bytesPerPixel = 4;
    int bytesPerRow = bytesPerPixel * 1;
    NSUInteger bitsPerComponent = 8;
    unsigned char pixelData[4] = {0, 0, 0, 0};
    CGContextRef context = CGBitmapContextCreate(pixelData, 1, 1, bitsPerComponent, bytesPerRow, colorSpace, (CGBitmapInfo)kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(colorSpace);
    CGContextSetBlendMode(context, kCGBlendModeCopy);
    
    // 将指定像素绘制到上下文中
    CGContextTranslateCTM(context, -pointX, pointY - height);
    CGContextDrawImage(context, CGRectMake(0.0f, 0.0f, width, height), cgImage);
    CGContextRelease(context);
    
    CGFloat red = (CGFloat)pixelData[0];
    CGFloat green = (CGFloat)pixelData[1];
    CGFloat blue = (CGFloat)pixelData[2];
    UIColor *color = COLOR(red, green, blue);
    return color;
}

@end
