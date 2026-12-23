//
//  StatusModel.h
//  Ours
//
//  Created by hao on 2023/1/6.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface StatusModel : NSObject

@property (nonatomic, strong) NSString *version;
@property (nonatomic, assign) BOOL needUpdate;
@property (nonatomic, copy) NSString *appUpdateUrl;

- (void)updateVersion:(NSMutableDictionary *)dic needUpdate:(ReturnBoolBlock)block sure:(ReturnNoneBlock)sureBlock cancel:(ReturnNoneBlock)cancelBlock;

@end

NS_ASSUME_NONNULL_END
