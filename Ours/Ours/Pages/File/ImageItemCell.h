//
//  ImageItemCell.h
//  Ours
//
//  Created by hao on 2023/5/8.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

#define ItemCellWidth ((ScreenWidth - 4*LeftMargin)/3)

@interface ImageItemCell : UICollectionViewCell
@property (nonatomic, strong) UIImageView *image;
- (void)loadImage:(NSString *)fileName path:(NSString *)path;
/// 音频列表：区分当前条目、播放中 / 暂停
- (void)updateAudioPlaybackAppearance:(BOOL)isCurrent playing:(BOOL)playing isAudioList:(BOOL)isAudioList;
@end

NS_ASSUME_NONNULL_END
