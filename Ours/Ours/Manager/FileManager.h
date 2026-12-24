//
//  FileManager.h
//  Ours
//
//  Created by hao on 2023/4/21.
//

#import <Foundation/Foundation.h>


NS_ASSUME_NONNULL_BEGIN

@interface FileManager : NSObject
+ (void)copyMusicZipToSanbox:(NSString *)path;
+ (void)copyLrcZipToSanbox:(NSString *)path;


@end

NS_ASSUME_NONNULL_END
