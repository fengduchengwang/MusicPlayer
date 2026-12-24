//
//  CacheManager.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "CacheManager.h"
#import "SignModel.h"

#define UserDefault [NSUserDefaults standardUserDefaults]

@implementation CacheManager

// 只缓存曲库对象和列表。图片由封面加载器按内存开销单独管理。
+ (NSCache *)objects {
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        cache = [NSCache new];
        cache.countLimit = 3000;
    });
    return cache;
}

+ (NSString *)archiveDirectory {
    return [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/Archive"];
}

+ (NSString *)findPath:(NSString *)key {
    if (![key isKindOfClass:NSString.class] || !key.length || [key containsString:@"/"]) return nil;
    NSString *directory = [self archiveDirectory];
    return [directory stringByAppendingPathComponent:[key stringByAppendingString:@".plist"]];
}

+ (void)cacheObject:(id)object key:(NSString *)key {
    if ([object isKindOfClass:MusicModel.class] || [object isKindOfClass:NSArray.class] ||
        [object isKindOfClass:NSDictionary.class]) {
        [self.objects setObject:[object copy] forKey:key];
    } else {
        [self.objects removeObjectForKey:key];
    }
}

+ (BOOL)saveObject:(id)object forKey:(NSString *)key {
    NSString *path = [self findPath:key];
    if (!path || !object) return NO;
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:object requiringSecureCoding:YES error:nil];
    if (!data) return NO;
    @synchronized (self) {
        NSFileManager *files = NSFileManager.defaultManager;
        if (![files createDirectoryAtPath:path.stringByDeletingLastPathComponent
              withIntermediateDirectories:YES attributes:nil error:nil]) return NO;
        if (![data writeToFile:path options:NSDataWritingAtomic error:nil]) return NO;
        [self cacheObject:object key:key];
        return YES;
    }
}

+ (void)deleteObjectForKey:(NSString *)key {
    NSString *path = [self findPath:key];
    if (!path) return;
    @synchronized (self) {
        [self.objects removeObjectForKey:key];
        NSFileManager *files = NSFileManager.defaultManager;
        if ([[files attributesOfItemAtPath:path error:nil].fileType isEqualToString:NSFileTypeRegular]) {
            [files removeItemAtPath:path error:nil];
        }
    }
}

+ (id)objectForKey:(NSString *)key {
    if (![key isKindOfClass:NSString.class] || !key.length) return nil;
    id cached = [self.objects objectForKey:key];
    if (cached) return cached;
    NSString *path = [self findPath:key];
    if (!path) return nil;
    static NSSet *classes;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        classes = [NSSet setWithObjects:NSString.class, NSNumber.class, NSArray.class, NSDictionary.class,
                   NSData.class, UIImage.class, MusicModel.class, SignModel.class, nil];
    });
    // 读取时允许旧的 keyed archive，但仅解码本应用使用的类型。
    @synchronized (self) {
        NSData *data = [NSData dataWithContentsOfFile:path];
        if (!data) return nil;
        @try {
            id value = [NSKeyedUnarchiver unarchivedObjectOfClasses:classes fromData:data error:nil];
            if (value) [self cacheObject:value key:key];
            return value;
        } @catch (NSException *exception) {
            return nil;
        }
    }
}

+ (void)setBool:(BOOL)object forKey:(NSString *)key {
    [UserDefault setBool:object forKey:key];
}

+ (void)setInt:(NSInteger)object forKey:(NSString *)key {
    [UserDefault setInteger:object forKey:key];
}

+ (void)setDouble:(double)object forKey:(NSString *)key {
    [UserDefault setDouble:object forKey:key];
}

+ (void)setFloat:(float)object forKey:(NSString *)key {
    [UserDefault setFloat:object forKey:key];
}

+ (void)setString:(NSString *)object forKey:(NSString *)key {
    [UserDefault setObject:object forKey:key];
}

+ (BOOL)boolValueForKey:(NSString *)key {
    return [UserDefault boolForKey:key];
}

+ (NSInteger)intValueForKey:(NSString *)key {
    return [UserDefault integerForKey:key];
}

+ (double)doubleValueForKey:(NSString *)key {
    return [UserDefault doubleForKey:key];
}

+ (float)floatValueForKey:(NSString *)key {
    return [UserDefault floatForKey:key];
}

+ (NSString *)stringValueForKey:(NSString *)key {
    return [UserDefault stringForKey:key];
}

@end
