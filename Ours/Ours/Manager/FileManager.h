//
//  FileManager.h
//  Ours
//
//  Created by hao on 2023/4/21.
//

#import <Foundation/Foundation.h>
#import "ZipArchive.h"

NS_ASSUME_NONNULL_BEGIN

@interface FileManager : NSObject
+ (void)copyFileToSanbox;
+ (void)copyMusicZipToSanbox:(NSString *)path;
+ (void)copyLrcZipToSanbox:(NSString *)path;
//初始化导入歌词和歌曲，只一次，不支持后续导入
+ (void)configMusicLrc;
@end

NS_ASSUME_NONNULL_END
