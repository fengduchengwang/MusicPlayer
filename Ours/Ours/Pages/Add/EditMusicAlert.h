//
//  EditMusicAlert.h
//  Ours
//
//  Created by hao on 2023/3/30.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface EditMusicAlert : UIView
@property (nonatomic, copy) ReturnDicBlock saveBlock;
- (id)initWithInfo:(NSMutableDictionary *)info;
- (void)show;
@end

NS_ASSUME_NONNULL_END
