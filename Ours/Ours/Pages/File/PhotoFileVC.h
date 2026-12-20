//
//  PhotoFileVC.h
//  Ours
//
//  Created by hao on 2023/5/6.
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface PhotoFileVC : BaseViewController
//1图片，2视频，3语音
@property (nonatomic, copy) NSString *type;
@end

NS_ASSUME_NONNULL_END
