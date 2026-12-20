//
//  SelectMusicAlert.h
//  Ours
//
//  Created by hao on 2023/4/4.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SelectMusicAlert : UIView
@property (nonatomic, copy) ReturnDicBlock saveBlock;
- (id)initWithPath:(NSString *)path;
- (void)show;
@end

NS_ASSUME_NONNULL_END
