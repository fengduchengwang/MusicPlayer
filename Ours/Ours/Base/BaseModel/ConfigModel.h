//
//  ConfigModel.h
//  Ours
//
//  Created by hao on 2023/1/6.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ConfigModel : NSObject

@property (nonatomic, copy) NSString *openScreenImageUrl;//启动广告图url
@property (nonatomic, strong) UIImageView *openScreenImage;//启动广告图
@property (nonatomic, copy) NSString *openScreenJumpUrl;//启动广告图跳转url

- (void)configData:(NSDictionary *)dic;

@end

NS_ASSUME_NONNULL_END
