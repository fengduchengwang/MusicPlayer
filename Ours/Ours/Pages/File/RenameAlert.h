//
//  RenameAlert.h
//  Ours
//
//  Created by hao on 2023/5/8.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RenameAlert : UIView
@property (nonatomic, copy) ReturnNoneBlock saveBlock;
- (id)initWithInfo:(NSString *)fileName;
- (void)show;
@end

NS_ASSUME_NONNULL_END
