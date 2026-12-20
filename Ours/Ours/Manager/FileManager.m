//
//  FileManager.m
//  Ours
//
//  Created by hao on 2023/4/21.
//

#import "FileManager.h"

#define FileName  @"video"

@implementation FileManager


+ (void)copyFileToSanbox {
    NSString * sourcePath = [[NSBundle mainBundle] pathForResource:FileName ofType:@"zip"];
    NSString *toPath =  [NSString stringWithFormat:@"%@/Documents/%@.zip",NSHomeDirectory(), FileName];
    BOOL success = NO;
    if (![[NSFileManager defaultManager] fileExistsAtPath:toPath]) {
        success = [[NSFileManager defaultManager] copyItemAtPath:sourcePath toPath:toPath error:NULL];
    }
    if (success) {
        [Tools showToast:@"copy success!"];
        [FileManager unzipfile];
    }else {
        [Tools showToast:@"copy faild!"];
    }
}

+ (void)unzipfile {
    NSString *path =  [NSString stringWithFormat:@"%@/Documents/%@.zip",NSHomeDirectory(), FileName];
    NSString *toPath =  [NSString stringWithFormat:@"%@/Documents",NSHomeDirectory()];
    [FileManager unZipFile:path to:toPath];
}

+ (BOOL)unZipFile:(NSString *)zipFilePath to:(NSString *)targetPath {
    ZipArchive *kqZipArchive = [[ZipArchive alloc] init];
    [kqZipArchive UnzipOpenFile:zipFilePath];
    BOOL result = [kqZipArchive UnzipFileTo:targetPath overWrite:YES];
    [kqZipArchive UnzipCloseFile];
    if (result) {
        [Tools showToast:@"unzip success!"];
        [FileManager deleteZipfile];
    }else {
        [Tools showToast:@"unzip faild!"];
    }
    return result;
}

+ (void)deleteZipfile {
    NSString *path = [NSString stringWithFormat:@"%@/Documents/%@.zip",NSHomeDirectory(), FileName];
    BOOL success = [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    if (success) {
        [Tools showToast:@"delete success!"];
    }else {
        [Tools showToast:@"delete failed!"];
    }
    NSString *pathTmp = [NSString stringWithFormat:@"%@/Documents/__MACOSX",NSHomeDirectory()];
    BOOL successTmp = [[NSFileManager defaultManager] removeItemAtPath:pathTmp error:nil];
    if (successTmp) {
        [Tools showToast:@"delete tmp success!"];
    }else {
        [Tools showToast:@"delete tmp failed!"];
    }
}







+ (void)copyMusicZipToSanbox:(NSString *)path {
    NSString *toPath =  [NSString stringWithFormat:@"%@/Documents/tmpmusic.zip",NSHomeDirectory()];
    BOOL success = NO;
    if (![[NSFileManager defaultManager] fileExistsAtPath:toPath]) {
        success = [[NSFileManager defaultManager] copyItemAtPath:path toPath:toPath error:NULL];
    }
    if (success) {
        [Tools showToast:@"copy music success!"];
        [self unzipMusicfile];
    }else {
        [Tools showToast:@"copy music faild!"];
    }
}

+ (void)copyLrcZipToSanbox:(NSString *)path {
    NSString *toPath =  [NSString stringWithFormat:@"%@/Documents/lrc.zip",NSHomeDirectory()];
    BOOL success = NO;
    if (![[NSFileManager defaultManager] fileExistsAtPath:toPath]) {
        success = [[NSFileManager defaultManager] copyItemAtPath:path toPath:toPath error:NULL];
    }
    if (success) {
        [Tools showToast:@"copy lrc success!"];
        [self unzipLrcfile];
    }else {
        [Tools showToast:@"copy lrc faild!"];
    }
}

+ (void)unzipMusicfile {
    NSString *path =  [NSString stringWithFormat:@"%@/Documents/tmpmusic.zip",NSHomeDirectory()];
    NSString *toPath =  [NSString stringWithFormat:@"%@/Documents",NSHomeDirectory()];
    ZipArchive *kqZipArchive = [[ZipArchive alloc] init];
    [kqZipArchive UnzipOpenFile:path];
    BOOL result = [kqZipArchive UnzipFileTo:toPath overWrite:YES];
    [kqZipArchive UnzipCloseFile];
    if (result) {
        [Tools showToast:@"unzip success!"];
        [self deleteMusicZipfile];
    }else {
       [Tools showToast:@"unzip faild!"];
    }
}

+ (void)unzipLrcfile {
    NSString *path =  [NSString stringWithFormat:@"%@/Documents/lrc.zip",NSHomeDirectory()];
    NSString *toPath =  [NSString stringWithFormat:@"%@/Documents",NSHomeDirectory()];
    ZipArchive *kqZipArchive = [[ZipArchive alloc] init];
    [kqZipArchive UnzipOpenFile:path];
    BOOL result = [kqZipArchive UnzipFileTo:toPath overWrite:YES];
    [kqZipArchive UnzipCloseFile];
    if (result) {
        [Tools showToast:@"unzip success!"];
        [self deleteLrcZipfile];
    }else {
       [Tools showToast:@"unzip faild!"];
    }
}

+ (void)deleteMusicZipfile {
    NSString *path = [NSString stringWithFormat:@"%@/Documents/tmpmusic.zip",NSHomeDirectory()];
    BOOL success = [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    if (success) {
//        [Tools showToast:@"delete success!"];
    }else {
//        [Tools showToast:@"delete failed!"];
    }
    NSString *pathTmp = [NSString stringWithFormat:@"%@/Documents/__MACOSX",NSHomeDirectory()];
    BOOL successTmp = [[NSFileManager defaultManager] removeItemAtPath:pathTmp error:nil];
    if (successTmp) {
//        [Tools showToast:@"delete tmp success!"];
    }else {
//        [Tools showToast:@"delete tmp failed!"];
    }
    [self addMusic];
}

+ (void)deleteLrcZipfile {
    NSString *path = [NSString stringWithFormat:@"%@/Documents/lrc.zip",NSHomeDirectory()];
    BOOL success = [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    if (success) {
//        [Tools showToast:@"delete success!"];
    }else {
//        [Tools showToast:@"delete failed!"];
    }
    NSString *pathTmp = [NSString stringWithFormat:@"%@/Documents/__MACOSX",NSHomeDirectory()];
    BOOL successTmp = [[NSFileManager defaultManager] removeItemAtPath:pathTmp error:nil];
    if (successTmp) {
//        [Tools showToast:@"delete tmp success!"];
    }else {
//        [Tools showToast:@"delete tmp failed!"];
    }
}

+ (void)addMusic {
    NSString *path = [NSString stringWithFormat:@"%@/Documents/tmpmusic",NSHomeDirectory()];
    NSFileManager *fm = [NSFileManager defaultManager];
    NSDirectoryEnumerator *dirEnum = [fm enumeratorAtPath:path];
    NSString *fileName;
    while (fileName = [dirEnum nextObject]) {
        NSMutableDictionary *info = [NSMutableDictionary dictionary];
        if ([fileName hasSuffix:@".mp3"]) {
            info[@"path"] = [path stringByAppendingPathComponent:fileName];
            fileName = [fileName substringToIndex:fileName.length - 4];
            info[@"name"] = NotNull(fileName);
        }
        [MusicManager importMusic:info];
    }
}

+ (void)configMusicLrc {
    NSString *path = [NSString stringWithFormat:@"%@/Documents/tmpmusic",NSHomeDirectory()];
    NSFileManager *fm = [NSFileManager defaultManager];
    NSDirectoryEnumerator *dirEnum = [fm enumeratorAtPath:path];
    NSString *fileName;
    while (fileName = [dirEnum nextObject]) {
        if ([fileName hasSuffix:@".mp3"]) {
            NSMutableDictionary *info = [NSMutableDictionary dictionary];
            info[@"path"] = [path stringByAppendingPathComponent:fileName];
            fileName = [fileName substringToIndex:fileName.length - 4];
            NSArray *array = [fileName componentsSeparatedByString:@" - "];
            if (array.count == 0) {
                info[@"name"] = @"歌名";
                info[@"singer"] = @"歌手";
                info[@"lrcname"] = @"";
            }else if (array.count == 1) {
                info[@"name"] = array[0];
                info[@"singer"] = @"歌手";
                info[@"lrcname"] = StrFormat(@"%@.lrc", array[0]);
            }else if (array.count > 1) {
                info[@"name"] = array[0];
                info[@"singer"] = array[1];
                info[@"lrcname"] = StrFormat(@"%@.lrc", fileName);
            }
            [MusicManager importMusic:info];
        }
    }
}

@end
