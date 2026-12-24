//
//  MusicManager.m
//  Ours
//
//  Created by hao on 2023/3/30.
//

#import "MusicManager.h"
#import "EditMusicAlert.h"
#import "SelectMusicAlert.h"
#import "FileManager.h"
#import <AudioToolbox/AudioToolbox.h>

@implementation MusicManager

static NSArray *stringsOnly(id value) {
    if (![value isKindOfClass:NSArray.class]) return @[];
    NSMutableOrderedSet *result = [NSMutableOrderedSet orderedSet];
    for (id item in value) {
        if ([item isKindOfClass:NSString.class] && [item length]) [result addObject:item];
    }
    return result.array;
}

static NSString *trim(id value) {
    return [value isKindOfClass:NSString.class] ?
        [value stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] : @"";
}

static BOOL safeFile(NSString *name) {
    return [name isKindOfClass:NSString.class] && name.length && [name isEqualToString:name.lastPathComponent] &&
        ![name isEqualToString:@"."] && ![name isEqualToString:@".."];
}

// 失效记录也可以删除，但异常的文件名绝不能导致整目录被递归删除。
static BOOL removeTrackFile(NSString *path) {
    NSFileManager *files = NSFileManager.defaultManager;
    NSError *error = nil;
    NSDictionary *attributes = [files attributesOfItemAtPath:path error:&error];
    if (attributes) {
        if (![attributes.fileType isEqualToString:NSFileTypeRegular]) return NO;
        if ([files removeItemAtPath:path error:&error]) return YES;
    }
    return [error.domain isEqualToString:NSCocoaErrorDomain] &&
        (error.code == NSFileNoSuchFileError || error.code == NSFileReadNoSuchFileError);
}

static void notify(NSString *name, id object) {
    [NSNotificationCenter.defaultCenter postNotificationName:name object:object];
}

// 同名导入曾使用「歌名.mp3-歌手」。只按原文件名匹配，展示信息可能已被编辑。
static NSString *correctedFilename(NSString *filename) {
    NSRange marker = [filename rangeOfString:@".mp3-" options:NSCaseInsensitiveSearch];
    if (marker.location == NSNotFound || !marker.location || NSMaxRange(marker) == filename.length) return nil;
    NSString *stem = [filename stringByReplacingCharactersInRange:marker withString:@"-"];
    return [stem stringByAppendingPathExtension:@"mp3"];
}

static NSString *filenameKey(NSString *filename) {
    return filename.precomposedStringWithCanonicalMapping.lowercaseString;
}

+ (BOOL)canOpenAudioAtPath:(NSString *)path {
    // 和播放页使用同一个解码器检查时长，不启动播放，也不激活音频会话。
    AVAudioPlayer *reader = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:path] error:nil];
    return isfinite(reader.duration) && reader.duration > 0;
}

+ (void)repairLegacyFilenamesWithCompletion:(void (^)(BOOL))completion {
    NSString *directory = App.musicPath;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        NSFileManager *files = NSFileManager.defaultManager;
        NSArray *ids = self.getAllMusicIds;
        NSMutableDictionary<NSString *, NSString *> *candidates = [NSMutableDictionary dictionary];
        NSCountedSet *claims = [NSCountedSet set];
        for (NSString *musicID in ids) {
            @autoreleasepool {
                NSString *original = [self getMusicWithId:musicID].filename;
                if (!original) continue;
                [claims addObject:filenameKey(original)];
                NSString *target = correctedFilename(original);
                if (!target || [files fileExistsAtPath:[directory stringByAppendingPathComponent:original]]) continue;
                [claims addObject:filenameKey(target)];
                candidates[musicID] = original;
            }
        }

        // 已被其他记录占用、存在多个匹配或无法打开的文件一律跳过。
        NSMutableDictionary *repairs = [NSMutableDictionary dictionary];
        for (NSString *musicID in candidates) {
            NSString *target = correctedFilename(candidates[musicID]);
            if ([claims countForObject:filenameKey(target)] != 1) continue;
            NSString *path = [directory stringByAppendingPathComponent:target];
            NSDictionary *attributes = [files attributesOfItemAtPath:path error:nil];
            if ([attributes.fileType isEqualToString:NSFileTypeRegular] && attributes.fileSize && [self canOpenAudioAtPath:path]) {
                repairs[musicID] = target;
            }
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            BOOL completed = ids.count > 0;
            BOOL changed = NO;
            NSSet *current = repairs.count ? [NSSet setWithArray:self.getAllMusicIds] : nil;
            for (NSString *musicID in repairs) {
                // 扫描期间可能刚编辑或删除过歌曲，只更新最新记录的文件名。
                if (![current containsObject:musicID]) continue;
                MusicModel *latest = [[self getMusicWithId:musicID] copy];
                if (![latest.filename isEqualToString:candidates[musicID]] ||
                    [files fileExistsAtPath:[directory stringByAppendingPathComponent:latest.filename]] ||
                    ![files fileExistsAtPath:[directory stringByAppendingPathComponent:repairs[musicID]]]) continue;
                latest.filename = repairs[musicID];
                if ([CacheManager saveObject:latest forKey:musicID]) changed = YES;
                else completed = NO;
            }
            if (changed) notify(@"MusicListUpdate", nil);
            completion(completed);
        });
    });
}

+ (NSArray *)shuffledIDs:(NSArray *)ids {
    NSMutableArray *items = [ids mutableCopy];
    for (NSUInteger count = items.count; count > 1; --count) {
        [items exchangeObjectAtIndex:count - 1 withObjectAtIndex:arc4random_uniform((uint32_t)count)];
    }
    return [items copy];
}

+ (void)randomAllMusics {
    NSArray *ids = [self shuffledIDs:self.getAllMusicIds];
    if ([CacheManager saveObject:ids forKey:AllMusicIds]) notify(@"MusicListUpdate", nil);
}

+ (void)deleteMusic:(NSString *)musicID {
    if (![musicID isKindOfClass:NSString.class] || !musicID.length) return;
    NSMutableArray *ids = [self.getAllMusicIds mutableCopy];
    if (![ids containsObject:musicID]) return;
    MusicModel *model = [self getMusicWithId:musicID];
    [ids removeObject:musicID];
    // 先提交索引，写入失败时保留原文件和收藏。
    if (![CacheManager saveObject:ids forKey:AllMusicIds]) {
        [Tools showToast:@"删除失败，请检查剩余空间"];
        return;
    }
    [self cancelLikeMusic:musicID];
    NSDictionary *store = self.playlists;
    NSMutableDictionary *lists = [store[@"lists"] mutableCopy];
    BOOL changed = NO;
    for (NSString *name in store[@"names"]) {
        if (![lists[name] isKindOfClass:NSArray.class] || ![lists[name] containsObject:musicID]) continue;
        NSMutableArray *remaining = [lists[name] mutableCopy];
        [remaining removeObject:musicID];
        lists[name] = [remaining copy];
        changed = YES;
    }
    if (changed) [self saveNames:store[@"names"] lists:lists];
    notify(@"MusicListUpdate", musicID);
    // 旧版歌单与歌曲共用归档目录，不能把同名的列表当作歌曲删掉。
    id record = model ?: [CacheManager objectForKey:musicID];
    if (!record || [record isKindOfClass:MusicModel.class]) [CacheManager deleteObjectForKey:musicID];
    BOOL removed = !model || removeTrackFile([App.musicPath stringByAppendingPathComponent:model.filename]);
    // 老版本可能让多首歌共用按歌名命名的歌词，只清理本曲独占的文件。
    if (safeFile(model.lrcname) && [model.lrcname isEqualToString:[musicID stringByAppendingPathExtension:@"lrc"]]) {
        if (!removeTrackFile([App.lrcPath stringByAppendingPathComponent:model.lrcname])) removed = NO;
    }
    [Tools showToast:removed ? @"已从曲库删除" : @"已从曲库删除，部分文件未能清理"];
}

+ (void)importMusic:(NSDictionary *)info {
    [self importFiles:@[info] completion:^(NSUInteger count) {
        [Tools showToast:count ? @"已添加到音乐" : @"添加失败，请检查文件或剩余空间"];
        NSString *path = info[@"path"];
        if (count && [path hasPrefix:NSTemporaryDirectory()]) [NSFileManager.defaultManager removeItemAtPath:path error:nil];
    }];
}

+ (NSDictionary *)tagsForFile:(AudioFileID)file {
    CFDictionaryRef metadata = NULL;
    UInt32 size = sizeof(metadata);
    AudioFileGetProperty(file, kAudioFilePropertyInfoDictionary, &size, &metadata);
    return CFBridgingRelease(metadata);
}

+ (void)importFiles:(NSArray<NSDictionary *> *)items completion:(void (^)(NSUInteger))completion {
    NSString *directory = App.musicPath;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSFileManager *files = NSFileManager.defaultManager;
        NSMutableArray *imported = [NSMutableArray array];
        for (NSDictionary *item in items) {
            @autoreleasepool {
                NSString *path = item[@"path"];
                NSString *title = trim(item[@"name"]);
                if (!title.length || ![path isKindOfClass:NSString.class] ||
                    ![path.pathExtension.lowercaseString isEqualToString:@"mp3"]) continue;
                NSDictionary *attributes = [files attributesOfItemAtPath:path error:nil];
                if (![attributes.fileType isEqualToString:NSFileTypeRegular] || !attributes.fileSize) continue;
                AudioFileID audio = NULL;
                NSURL *url = [NSURL fileURLWithPath:path];
                if (AudioFileOpenURL((__bridge CFURLRef)url, kAudioFileReadPermission, 0, &audio) != noErr) continue;
                NSDictionary *tags = [item[@"readTags"] boolValue] ? [self tagsForFile:audio] : nil;
                AudioFileClose(audio);
                MusicModel *model = [MusicModel new];
                model.name = trim(tags[@"title"]).length ? trim(tags[@"title"]) : title;
                model.singer = trim(tags[@"artist"]).length ? trim(tags[@"artist"]) : trim(item[@"singer"]);
                model.time = [NSString stringWithFormat:@"%.0f", NSDate.date.timeIntervalSince1970 * 1000];
                model.idStr = NSUUID.UUID.UUIDString;
                model.filename = [model.idStr stringByAppendingPathExtension:@"mp3"];
                if (safeFile(item[@"lrcname"])) model.lrcname = item[@"lrcname"];
                NSString *target = [directory stringByAppendingPathComponent:model.filename];
                if (![files copyItemAtPath:path toPath:target error:nil]) continue;
                if (![CacheManager saveObject:model forKey:model.idStr]) {
                    [files removeItemAtPath:target error:nil];
                    continue;
                }
                [imported addObject:model.idStr];
            }
        }
        // 只在主线程合并一次，避免批量导入时覆盖同时发生的删除或排序。
        dispatch_async(dispatch_get_main_queue(), ^{
            if (imported.count) {
                NSArray *updated = [imported arrayByAddingObjectsFromArray:self.getAllMusicIds];
                if ([CacheManager saveObject:updated forKey:AllMusicIds]) {
                    notify(@"MusicListUpdate", nil);
                } else {
                    for (NSString *musicID in imported) {
                        [CacheManager deleteObjectForKey:musicID];
                        NSString *file = [musicID stringByAppendingPathExtension:@"mp3"];
                        [files removeItemAtPath:[directory stringByAppendingPathComponent:file] error:nil];
                    }
                    [imported removeAllObjects];
                }
            }
            completion(imported.count);
        });
    });
}

+ (NSArray *)getAllMusics {
    return [self getMusicsWithIds:self.getAllMusicIds];
}

+ (NSArray *)getAllMusicIds {
    return stringsOnly([CacheManager objectForKey:AllMusicIds]);
}

+ (MusicModel *)getMusicWithId:(NSString *)musicID {
    if (![musicID isKindOfClass:NSString.class] || !musicID.length) return nil;
    MusicModel *model = [CacheManager objectForKey:musicID];
    if (![model isKindOfClass:MusicModel.class] || ![model.idStr isEqualToString:musicID] ||
        !safeFile(model.filename)) return nil;
    return model;
}

+ (NSArray *)getMusicsWithIds:(NSArray *)ids {
    NSMutableArray *musics = [NSMutableArray arrayWithCapacity:ids.count];
    for (NSString *musicID in ids) {
        MusicModel *model = [self getMusicWithId:musicID];
        if (model) [musics addObject:model];
    }
    return [musics copy];
}

+ (NSArray *)getLikeMusicIds {
    return stringsOnly([CacheManager objectForKey:LikeMusicIds]);
}

+ (BOOL)musicIsLike:(NSString *)musicID {
    static NSArray *snapshot;
    static NSSet *favorites;
    NSArray *current = [CacheManager objectForKey:LikeMusicIds];
    if (snapshot != current) {
        snapshot = current;
        favorites = [NSSet setWithArray:stringsOnly(current)];
    }
    return musicID.length && [favorites containsObject:musicID];
}

+ (void)saveFavorites:(NSArray *)ids {
    if ([CacheManager saveObject:ids forKey:LikeMusicIds]) notify(@"LikeListUpdate", nil);
    else [Tools showToast:@"收藏保存失败"];
}

+ (void)likeMusic:(NSString *)musicID {
    if (!musicID.length || [self musicIsLike:musicID] || ![self getMusicWithId:musicID]) return;
    [self saveFavorites:[@[musicID] arrayByAddingObjectsFromArray:self.getLikeMusicIds]];
}

+ (void)cancelLikeMusic:(NSString *)musicID {
    if (![self musicIsLike:musicID]) return;
    NSMutableArray *ids = [self.getLikeMusicIds mutableCopy];
    [ids removeObject:musicID];
    [self saveFavorites:ids];
}

+ (void)likeMusicToTop:(NSString *)musicID {
    if (![self musicIsLike:musicID]) return;
    NSMutableArray *ids = [self.getLikeMusicIds mutableCopy];
    [ids removeObject:musicID];
    [ids insertObject:musicID atIndex:0];
    [self saveFavorites:ids];
}

+ (void)addLrc:(NSDictionary *)info {
    NSString *path = info[@"path"];
    if (![path isKindOfClass:NSString.class] || !path.length) return;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSData *data = [NSData dataWithContentsOfFile:path];
        dispatch_async(dispatch_get_main_queue(), ^{ [self saveLyrics:data musicID:info[@"musicId"]]; });
    });
}

+ (BOOL)addLrcContent:(NSString *)content ids:(NSString *)musicID {
    if (![content isKindOfClass:NSString.class]) return NO;
    return [self saveLyrics:[content dataUsingEncoding:NSUTF8StringEncoding] musicID:musicID];
}

+ (BOOL)saveLyrics:(NSData *)data musicID:(NSString *)musicID {
    MusicModel *model = [[self getMusicWithId:musicID] copy];
    if (!data.length || !model || !safeFile(musicID)) {
        [Tools showToast:@"没有可导入的歌词"];
        return NO;
    }
    model.lrcname = [musicID stringByAppendingPathExtension:@"lrc"];
    NSString *path = [App.lrcPath stringByAppendingPathComponent:model.lrcname];
    if (![data writeToFile:path options:NSDataWritingAtomic error:nil] ||
        ![CacheManager saveObject:model forKey:musicID]) {
        [Tools showToast:@"歌词保存失败"];
        return NO;
    }
    notify(@"LyricsUpdated", musicID);
    [Tools showToast:@"歌词已更新"];
    return YES;
}

+ (void)shareMusic {
    NSUserDefaults *userDefaults = [[NSUserDefaults alloc] initWithSuiteName:GroupId];
    NSURL *container = [NSFileManager.defaultManager containerURLForSecurityApplicationGroupIdentifier:GroupId];
    if (!container) return;
    NSString *file = [userDefaults stringForKey:@"SharedFile"];
    NSString *flag = [userDefaults boolForKey:@"NewMusicFlag"] ? @"NewMusicFlag" :
        ([userDefaults boolForKey:@"NewLrcFlag"] ? @"NewLrcFlag" :
        ([userDefaults boolForKey:@"NewZipFlag"] ? @"NewZipFlag" : nil));
    if (!flag) return;
    NSDictionary *legacy = @{@"NewMusicFlag":@"tmpMusic.mp3", @"NewLrcFlag":@"tmpLrc.lrc", @"NewZipFlag":@"tmpZip.zip"};
    NSString *expected = legacy[flag];
    if (!safeFile(file) || ![file.pathExtension isEqualToString:expected.pathExtension] ||
        ![[NSUUID alloc] initWithUUIDString:file.stringByDeletingPathExtension]) file = expected;
    NSURL *source = [container URLByAppendingPathComponent:file];
    NSURL *staged = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:file]];
    if (![NSFileManager.defaultManager fileExistsAtPath:source.path]) {
        [userDefaults setBool:NO forKey:flag];
        [Tools showToast:@"共享文件不存在，请重新分享"];
        return;
    }
    if ([file isEqualToString:expected]) staged = source;
    else if (![NSFileManager.defaultManager moveItemAtURL:source toURL:staged error:nil]) {
        [Tools showToast:@"暂时无法读取共享文件，请稍后重试"];
        return;
    }
    [userDefaults removeObjectForKey:@"SharedFile"];
    [userDefaults setBool:NO forKey:flag];
    NSString *title = [userDefaults stringForKey:@"SharedTrackName"] ?: @"";
    [userDefaults removeObjectForKey:@"SharedTrackName"];
    [self openLocalFile:staged title:title];
}

+ (void)openLocalFile:(NSURL *)file title:(NSString *)title {
    NSString *ext = file.pathExtension.lowercaseString;
    if ([ext isEqualToString:@"mp3"]) {
        [self copyMusic:file info:[@{@"name":title} mutableCopy]];
    } else if ([ext isEqualToString:@"lrc"]) {
        if (!self.getAllMusicIds.count) {
            [Tools showToast:@"请先导入歌曲"];
            return;
        }
        [self showLrcView:file.path];
    } else if ([ext isEqualToString:@"zip"]) {
        NSString *dirPath = file.path;
        UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:nil message:@"请选择文件类型" preferredStyle:UIAlertControllerStyleActionSheet];
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            NSLog(@"取消");
        }];
        UIAlertAction *music = [UIAlertAction actionWithTitle:@"歌曲" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [FileManager copyMusicZipToSanbox:dirPath];
        }];
        UIAlertAction *lrc = [UIAlertAction actionWithTitle:@"歌词" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [FileManager copyLrcZipToSanbox:dirPath];
        }];
        [alertVC addAction:cancel];
        [alertVC addAction:music];
        [alertVC addAction:lrc];
        [VC presentViewController:alertVC animated:YES completion:nil];
    } else {
        [Tools showToast:@"请选择 MP3、LRC 或 ZIP 文件"];
    }
}

+ (void)copyMusic:(NSURL *)filePath info:(NSMutableDictionary *)info {
    if (!filePath.isFileURL || ![filePath.pathExtension.lowercaseString isEqualToString:@"mp3"]) {
        [Tools showToast:@"不支持的文件格式"];
        return;
    }
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        AudioFileID audio = NULL;
        if (AudioFileOpenURL((__bridge CFURLRef)filePath, kAudioFileReadPermission, 0, &audio) != noErr) {
            [Tools showToast:@"无法读取音频文件"];
            return;
        }
        NSDictionary *tags = [self tagsForFile:audio];
        AudioFileClose(audio);
        NSMutableDictionary *metadata = [info mutableCopy];
        metadata[@"path"] = filePath.path;
        if (trim(tags[@"artist"]).length) metadata[@"singer"] = trim(tags[@"artist"]);
        if (trim(tags[@"title"]).length) metadata[@"name"] = trim(tags[@"title"]);
        dispatch_async(dispatch_get_main_queue(), ^{ [self showEditView:metadata]; });
    });
}

+ (void)showEditView:(id)object {
    kWeakself;
    NSMutableDictionary *info = (NSMutableDictionary *)object;
    info[@"title"] = @"是否添加到音乐？";
    EditMusicAlert *alert = [[EditMusicAlert alloc] initWithInfo:info];
    alert.saveBlock = ^(NSDictionary *dic) {
        [weakSelf importMusic:dic];
    };
    [alert show];
}

+ (void)showLrcView:(id)object {
    kWeakself;
    NSString *path = (NSString *)object;
    SelectMusicAlert *alert = [[SelectMusicAlert alloc] initWithPath:path];
    alert.saveBlock = ^(NSDictionary *dic) {
        [weakSelf addLrc:dic];
    };
    [alert show];
}

+ (void)editMusic:(NSString *)musicID {
    MusicModel *music = [self getMusicWithId:musicID];
    if (!music) return;
    NSMutableDictionary *info = [@{@"name":music.name ?: @"", @"singer":music.singer ?: @"", @"title":@"编辑歌曲信息"} mutableCopy];
    EditMusicAlert *alert = [[EditMusicAlert alloc] initWithInfo:info];
    alert.saveBlock = ^(NSDictionary *dic) {
        MusicModel *updated = [[self getMusicWithId:musicID] copy];
        if (!updated) return;
        updated.name = trim(dic[@"name"]);
        updated.singer = trim(dic[@"singer"]);
        if ([CacheManager saveObject:updated forKey:musicID]) notify(@"MusicListUpdate", nil);
        else [Tools showToast:@"歌曲信息保存失败"];
    };
    [alert show];
}

+ (NSDictionary<NSString *, NSArray *> *)singerGroups {
    NSMutableDictionary *groups = [NSMutableDictionary dictionary];
    for (NSString *musicID in self.getAllMusicIds) {
        MusicModel *music = [self getMusicWithId:musicID];
        if (!music) continue;
        NSString *name = music.singer.length ? music.singer : @"未知";
        if (!groups[name]) groups[name] = [NSMutableArray array];
        [groups[name] addObject:musicID];
    }
    return [groups copy];
}

+ (NSArray *)getLAllSingers {
    return self.singerGroups.allKeys;
}

+ (NSArray *)getSingerMusics:(NSString *)singer {
    return [self.singerGroups[singer] copy] ?: @[];
}

// 歌单名称只作为字典键。旧歌单首次编辑时整组原子保存，旧文件保留。
static NSString *const PlaylistStore = @"Player.Playlists.v2";

+ (NSDictionary *)playlists {
    NSDictionary *store = [CacheManager objectForKey:PlaylistStore];
    if ([store isKindOfClass:NSDictionary.class] && [store[@"lists"] isKindOfClass:NSDictionary.class] &&
        [store[@"names"] isKindOfClass:NSArray.class]) {
        return @{@"names":stringsOnly(store[@"names"]), @"lists":store[@"lists"]};
    }
    NSArray *names = stringsOnly([CacheManager objectForKey:SongListNames]);
    NSMutableDictionary *lists = [NSMutableDictionary dictionary];
    for (NSString *name in names) lists[name] = stringsOnly([CacheManager objectForKey:name]);
    return @{@"names":names, @"lists":[lists copy]};
}

+ (BOOL)saveNames:(NSArray *)names lists:(NSDictionary *)lists {
    if (![CacheManager saveObject:@{@"names":[names copy], @"lists":[lists copy]} forKey:PlaylistStore]) {
        [Tools showToast:@"歌单保存失败"];
        return NO;
    }
    notify(@"SongListUpdate", nil);
    return YES;
}

+ (NSArray *)getSongListNames {
    return self.playlists[@"names"];
}

+ (BOOL)newSongList:(NSString *)name {
    return [self renameSongList:@"" newName:name];
}

+ (BOOL)renameSongList:(NSString *)oldName newName:(NSString *)newName {
    NSString *name = trim(newName);
    if (!name.length) {
        [Tools showToast:@"请输入歌单名称"];
        return NO;
    }
    NSDictionary *store = self.playlists;
    NSMutableArray *names = [store[@"names"] mutableCopy];
    NSMutableDictionary *lists = [store[@"lists"] mutableCopy];
    if ([name isEqualToString:oldName]) return [names containsObject:name];
    if ([names containsObject:name]) {
        [Tools showToast:@"歌单名称已存在"];
        return NO;
    }
    if (oldName.length) {
        NSUInteger index = [names indexOfObject:oldName];
        if (index == NSNotFound) return NO;
        names[index] = name;
        lists[name] = lists[oldName] ?: @[];
        [lists removeObjectForKey:oldName];
    } else {
        [names addObject:name];
        lists[name] = @[];
    }
    if (![self saveNames:names lists:lists]) return NO;
    if (oldName.length) {
        [NSNotificationCenter.defaultCenter postNotificationName:@"PlaylistRenamed" object:oldName userInfo:@{@"name":name}];
    }
    return YES;
}

+ (void)deleteSongList:(NSString *)name {
    NSDictionary *store = self.playlists;
    NSMutableArray *names = [store[@"names"] mutableCopy];
    if (![names containsObject:name]) return;
    NSMutableDictionary *lists = [store[@"lists"] mutableCopy];
    [names removeObject:name];
    [lists removeObjectForKey:name];
    [self saveNames:names lists:lists];
}

+ (NSArray *)getSongListWithName:(NSString *)name {
    return name.length ? stringsOnly(self.playlists[@"lists"][name]) : @[];
}

+ (void)addMusic:(NSString *)musicID toSongList:(NSString *)name {
    if (musicID.length) [self addMusicIDs:@[musicID] toSongList:name];
}

+ (void)addMusicIDs:(NSArray *)ids toSongList:(NSString *)name {
    NSDictionary *store = self.playlists;
    NSMutableDictionary *lists = [store[@"lists"] mutableCopy];
    if (!lists[name]) return;
    NSSet *available = [NSSet setWithArray:self.getAllMusicIds];
    NSMutableOrderedSet *newIDs = [NSMutableOrderedSet orderedSetWithArray:stringsOnly(ids)];
    [newIDs intersectSet:available];
    [newIDs minusSet:[NSSet setWithArray:lists[name]]];
    if (!newIDs.count) {
        [Tools showToast:@"歌单中已有这些歌曲"];
        return;
    }
    lists[name] = [newIDs.array arrayByAddingObjectsFromArray:lists[name]];
    if ([self saveNames:store[@"names"] lists:lists]) [Tools showToast:@"已添加到歌单"];
}

+ (void)removeMusic:(NSString *)musicID fromSongList:(NSString *)name {
    NSDictionary *store = self.playlists;
    NSMutableDictionary *lists = [store[@"lists"] mutableCopy];
    NSMutableArray *ids = [lists[name] mutableCopy];
    if (![ids containsObject:musicID]) return;
    [ids removeObject:musicID];
    lists[name] = [ids copy];
    [self saveNames:store[@"names"] lists:lists];
}

+ (NSOperation *)searchIDs:(NSArray<NSString *> *)ids query:(NSString *)query completion:(void (^)(NSArray *))completion {
    static NSOperationQueue *queue;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        queue = [NSOperationQueue new];
        queue.maxConcurrentOperationCount = 2;
        queue.qualityOfService = NSQualityOfServiceUserInitiated;
    });
    NSString *term = trim(query);
    NSBlockOperation *operation = [NSBlockOperation new];
    __weak NSOperation *weakOperation = operation;
    [operation addExecutionBlock:^{
        NSOperation *task = weakOperation;
        NSMutableArray *matches = [NSMutableArray array];
        for (NSString *key in ids) {
            if (task.cancelled) return;
            @autoreleasepool {
                MusicModel *music = [self getMusicWithId:key];
                if (!music) continue;
                if (!term.length || [music.name localizedStandardContainsString:term] ||
                    [music.singer localizedStandardContainsString:term]) [matches addObject:key];
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!task.cancelled) completion([matches copy]);
        });
    }];
    [queue addOperation:operation];
    return operation;
}

@end
