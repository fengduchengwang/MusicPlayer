//
//  ListView.h
//  Ours
//
//  Created by hao on 2023/4/25.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ListView : UIButton

@property (nonatomic, strong) UIImageView *lead;
@property (nonatomic, strong) UILabel *title;
@property (nonatomic, strong) ImageTextBtn *right;
- (id)initWithFrame:(CGRect)frame dic:(NSDictionary *)dic;
@end

NS_ASSUME_NONNULL_END
