#import "FileManager.h"
#import <SSZipArchive/SSZipArchive.h>

@implementation FileManager

+ (void)copyMusicZipToSanbox:(NSString *)path {
    [self extract:path music:YES];
}

+ (void)copyLrcZipToSanbox:(NSString *)path {
    [self extract:path music:NO];
}

// 每次解压到独立的临时目录，避免旧包、同名文件或其他类型的条目覆盖曲库。
+ (void)extract:(NSString *)path music:(BOOL)music {
    if (!path.length) return;
    [Tools showToast:music ? @"正在导入歌曲…" : @"正在导入歌词…"];
    NSString *lyrics = App.lrcPath;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSFileManager *files = NSFileManager.defaultManager;
        NSString *folder = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
        NSNumber *size = [SSZipArchive payloadSizeForArchiveAtPath:path error:nil];
        NSNumber *free = [files attributesOfFileSystemForPath:NSHomeDirectory() error:nil][NSFileSystemFreeSize];
        BOOL hasSpace = free == nil || size.unsignedLongLongValue <= free.unsignedLongLongValue / 2;
        BOOL ok = size != nil && hasSpace && [SSZipArchive unzipFileAtPath:path toDestination:folder
           preserveAttributes:NO overwrite:NO nestedZipLevel:0 password:nil error:nil delegate:nil
           progressHandler:nil completionHandler:nil];
        NSMutableArray *tracks = [NSMutableArray array];
        NSMutableDictionary *captions = [NSMutableDictionary dictionary];
        if (ok) {
            NSURL *root = [NSURL fileURLWithPath:folder isDirectory:YES];
            NSString *prefix = [root.URLByResolvingSymlinksInPath.path stringByAppendingString:@"/"];
            NSDirectoryEnumerator *entries = [files enumeratorAtURL:root includingPropertiesForKeys:@[NSURLIsRegularFileKey]
                options:NSDirectoryEnumerationSkipsHiddenFiles errorHandler:nil];
            for (NSURL *url in entries) {
                if ([url.pathComponents containsObject:@"__MACOSX"]) { [entries skipDescendants]; continue; }
                NSNumber *regular;
                [url getResourceValue:&regular forKey:NSURLIsRegularFileKey error:nil];
                if (!regular.boolValue || ![url.URLByResolvingSymlinksInPath.path hasPrefix:prefix]) continue;
                NSString *title = url.lastPathComponent.stringByDeletingPathExtension;
                if (!title.length) continue;
                NSString *lrc = [title stringByAppendingPathExtension:@"lrc"];
                NSString *lrcPath = [lyrics stringByAppendingPathComponent:lrc];
                if (music && [url.pathExtension.lowercaseString isEqualToString:@"mp3"]) {
                    NSMutableDictionary *info = [@{@"name":title, @"path":url.path, @"readTags":@YES} mutableCopy];
                    if ([files fileExistsAtPath:lrcPath]) info[@"lrcname"] = lrc;
                    [tracks addObject:info];
                } else if (!music && [url.pathExtension.lowercaseString isEqualToString:@"lrc"]) {
                    if ([files copyItemAtPath:url.path toPath:lrcPath error:nil]) captions[title] = lrc;
                }
            }
        }
        void (^finish)(NSUInteger) = ^(NSUInteger count) {
            dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
                [files removeItemAtPath:folder error:nil];
            });
            if (!ok) [Tools showToast:hasSpace ? @"无法解压，请检查压缩包" : @"剩余空间不足"];
            else if (!count) [Tools showToast:music ? @"没有可导入的 MP3 文件" : @"没有新的 LRC 文件"];
            else [Tools showToast:[NSString stringWithFormat:@"已导入 %lu %@", (unsigned long)count, music ? @"首歌曲" : @"份歌词"]];
        };
        if (captions.count) {
            for (MusicModel *musicModel in MusicManager.getAllMusics) {
                if (musicModel.lrcname.length && [files fileExistsAtPath:[lyrics stringByAppendingPathComponent:musicModel.lrcname]]) continue;
                NSString *match = captions[musicModel.idStr] ?: captions[musicModel.name ?: @""] ?: captions[musicModel.filename.stringByDeletingPathExtension];
                if (!match) continue;
                MusicModel *updated = [musicModel copy];
                updated.lrcname = match;
                [CacheManager saveObject:updated forKey:updated.idStr];
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (captions.count) [NSNotificationCenter.defaultCenter postNotificationName:@"LyricsUpdated" object:nil];
            if (tracks.count) [MusicManager importFiles:tracks completion:finish];
            else finish(captions.count);
        });
    });
}

@end
