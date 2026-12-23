//
//  MusicAddAlert.h
//  Ours
//
//  Created by hao on 2023/5/12.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MusicAddAlert : UIView
@property (nonatomic, copy) ReturnArrBlock saveBlock;
- (id)initWithName:(NSString *)listName;
- (void)show;
@end

NS_ASSUME_NONNULL_END
