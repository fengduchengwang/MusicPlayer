//
//  EditSongListAlert.h
//  Ours
//
//  Created by hao on 2023/4/28.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface EditSongListAlert : UIView
@property (nonatomic, copy, nullable) void (^created)(NSString *name);
- (id)initWithName:(NSString *)name;
- (void)show;
@end

NS_ASSUME_NONNULL_END
