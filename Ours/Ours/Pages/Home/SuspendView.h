//
//  SuspendView.h
//  Ours
//
//  Created by hao on 2023/4/4.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SuspendView : UIView
@property (nonatomic, copy) ReturnNoneBlock clickBlock;
@property (nonatomic, copy, nullable) ReturnNoneBlock positionChanged;
- (id)initWithFrame:(CGRect)frame;
- (void)setPlayStatus:(BOOL)isPlaying;
- (void)setPlaySinger:(nullable NSString *)musicId;
@end

NS_ASSUME_NONNULL_END
