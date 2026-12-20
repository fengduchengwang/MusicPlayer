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

@implementation MusicManager

+ (void)deleteMusic:(NSString *)idStr {
    if (idStr.length == 0) {
        return;
    }
    [self cancelLikeMusic:idStr];
    MusicModel *model = [CacheManager objectForKey:idStr];
    NSError *error = nil;
    BOOL success = [[NSFileManager defaultManager] removeItemAtPath:StrFormat(@"%@%@", App.musicPath, model.filename) error:&error];
    if (success) {
        //删对象
        [CacheManager deleteObjectForKey:idStr];
        //删id
        NSArray *arr = [CacheManager objectForKey:AllMusicIds];
        NSMutableArray *arrM = [NSMutableArray arrayWithArray:arr];
        [arrM removeObject:model.idStr];
        [CacheManager saveObject:[arrM copy] forKey:AllMusicIds];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"MusicListUpdate" object:nil];
        [Tools showToast:@"删除成功!"];
    }else {
        [Tools showToast:@"删除失败!"];
    }
}

+ (void)importMusic:(NSDictionary *)info {
    NSString *path = info[@"path"];
    if (path.length == 0) {
        return;
    }
    MusicModel *model = [[MusicModel alloc] init];
    model.name = info[@"name"];
    model.singer = info[@"singer"];
    model.lrcname = info[@"lrcname"];
    model.time = StrFormat(@"%ld", (long)([[NSDate date] timeIntervalSince1970]*1000));
    model.filename = StrFormat(@"%@.mp3", model.name);
    model.idStr = StrFormat(@"%@%@", model.time, model.name);
    NSString *toPath = StrFormat(@"%@%@", App.musicPath, model.filename);
    NSError *error = nil;
    BOOL exist = [[NSFileManager defaultManager] fileExistsAtPath:toPath];
    if (exist) {
        model.filename = StrFormat(@"%@-%@", model.filename, model.singer);
        toPath = StrFormat(@"%@%@", App.musicPath, model.filename);
    }
    BOOL isSuccess = [[NSFileManager defaultManager] copyItemAtPath:path toPath:toPath error:&error];
    if (isSuccess) {
        //存对象
        [CacheManager saveObject:model forKey:model.idStr];
        //存id
        NSArray *arr = [CacheManager objectForKey:AllMusicIds];
        NSMutableArray *arrM = [NSMutableArray arrayWithArray:arr];
        [arrM insertObject:model.idStr atIndex:0];
        [CacheManager saveObject:[arrM copy] forKey:AllMusicIds];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"MusicListUpdate" object:nil];
//        [Tools showToast:@"添加成功!"];
        NSLog(@"%@添加成功!", model.name);
        [[NSFileManager defaultManager] removeItemAtPath:path error:&error];
    }else {
//        [Tools showToast:@"添加失败!"];
        NSLog(@"%@添加失败!", model.name);
    }
}

+ (NSArray *)getAllMusics {
    return [self getMusicsWithIds:[self getAllMusicIds]];
}

+ (NSArray *)getAllMusicIds {
    NSArray *arr = [CacheManager objectForKey:AllMusicIds];
    return arr;
}

+ (MusicModel *)getMusicWithId:(NSString *)idString {
    MusicModel *model = [CacheManager objectForKey:idString];
    return model;
}

+ (NSArray *)getMusicsWithIds:(NSArray *)idStrings {
    NSMutableArray *musics = [NSMutableArray array];
    for (NSString *string in idStrings) {
        MusicModel *music = [self getMusicWithId:string];
        [musics addObject:music];
    }
    return [musics copy];
}

+ (NSArray *)getLikeMusicIds {
    NSArray *arr = [CacheManager objectForKey:LikeMusicIds];
    return arr;
}

+ (BOOL)musicIsLike:(NSString *)musicId {
    NSArray *arr = [CacheManager objectForKey:LikeMusicIds];
    return [arr containsObject:musicId];
}

+ (void)likeMusic:(NSString *)musicId {
    NSArray *arr = [CacheManager objectForKey:LikeMusicIds];
    NSMutableArray *arrM = [NSMutableArray arrayWithArray:arr];
    [arrM insertObject:musicId atIndex:0];
    [CacheManager saveObject:[arrM copy] forKey:LikeMusicIds];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"LikeListUpdate" object:nil];
}

+ (void)cancelLikeMusic:(NSString *)musicId {
    NSArray *arr = [CacheManager objectForKey:LikeMusicIds];
    NSMutableArray *arrM = [NSMutableArray arrayWithArray:arr];
    [arrM removeObject:musicId];
    [CacheManager saveObject:[arrM copy] forKey:LikeMusicIds];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"LikeListUpdate" object:nil];
}

+ (void)likeMusicToTop:(NSString *)musicId {
    NSArray *arr = [CacheManager objectForKey:LikeMusicIds];
    NSMutableArray *arrM = [NSMutableArray arrayWithArray:arr];
    [arrM removeObject:musicId];
    [arrM insertObject:musicId atIndex:0];
    [CacheManager saveObject:[arrM copy] forKey:LikeMusicIds];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"LikeListUpdate" object:nil];
}

+ (void)addLrc:(NSDictionary *)info {
    NSString *path = info[@"path"];
    NSString *musicId = info[@"musicId"];
    if (path.length == 0 || musicId.length == 0) {
        return;
    }
    MusicModel *model = [self getMusicWithId:musicId];
    model.lrcname = StrFormat(@"%@.lrc", musicId);
    NSString *newPath = StrFormat(@"%@%@", App.lrcPath, model.lrcname);
    [[NSFileManager defaultManager] removeItemAtPath:newPath error:nil];
    BOOL success = [[NSFileManager defaultManager] copyItemAtPath:path toPath:newPath error:nil];
    if (success) {
        [CacheManager saveObject:model forKey:model.idStr];
        [Tools showToast:@"歌词导入成功!"];
    }else {
        [Tools showToast:@"歌词导入失败!"];
    }
}

+ (void)addLrcContent:(NSString *)content ids:(NSString *)musicId {
    if (content.length == 0 || musicId.length == 0) {
        return;
    }
    MusicModel *model = [self getMusicWithId:musicId];
    model.lrcname = StrFormat(@"%@.lrc", musicId);
    NSString *newPath = StrFormat(@"%@%@", App.lrcPath, model.lrcname);
    BOOL success = [content writeToFile:newPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    if (success) {
        [CacheManager saveObject:model forKey:model.idStr];
        [Tools showToast:@"歌词导入成功!"];
    }else {
        [Tools showToast:@"歌词导入失败!"];
    }
}

+ (void)shareMusic {
    NSUserDefaults *userDefaults = [[NSUserDefaults alloc] initWithSuiteName:GroupId];
    
    NSString *audioPath = [userDefaults stringForKey:@"NewAudioPath"];
    if (audioPath.length > 0) {
        [Tools showHud:@"compressing..."];
        [userDefaults setValue:@"" forKey:@"NewAudioPath"];
        NSString *time = StrFormat(@"%ld", (long)([[NSDate date] timeIntervalSince1970]));
        NSString *toPath = StrFormat(@"%@%@.m4a", App.audioPath, time);
        NSString *sourceAudioPath = [audioPath copy];
        [Tools saveCompressedAudioFromPath:sourceAudioPath toPath:toPath completion:^(BOOL value) {
            if (value) {
                [Tools showToast:@"add success!"];
            } else {
                [Tools showToast:@"add failed!"];
            }
            [Tools hideHud];
        }];
        return;
    }
    
    NSString *imagePath = [userDefaults stringForKey:@"NewImagePath"];
    if (imagePath.length > 0) {
        [Tools showHud:@"compressing..."];
        [userDefaults setValue:@"" forKey:@"NewImagePath"];
        NSString *time = StrFormat(@"%ld", (long)([[NSDate date] timeIntervalSince1970]));
        NSString *toPath = StrFormat(@"%@%@.jpg", App.imagePath, time);
        BOOL isSuccess = [Tools saveCompressedImageFromPath:imagePath toPath:toPath];
        if (isSuccess) {
            [Tools showToast:@"add success!"];
        } else {
            [Tools showToast:@"add failed!"];
        }
        [Tools hideHud];
        return;
    }
    
    NSString *videoPath = [userDefaults stringForKey:@"NewVideoPath"];
    if (videoPath.length > 0) {
        [Tools showHud:@"compressing..."];
        [userDefaults setValue:@"" forKey:@"NewVideoPath"];
        NSString *time = StrFormat(@"%ld", (long)([[NSDate date] timeIntervalSince1970]));
        NSString *toPath = StrFormat(@"%@%@.mp4", App.videoPath, time);
        NSString *sourceVideoPath = [videoPath copy];
        [Tools saveCompressedVideoFromPath:sourceVideoPath toPath:toPath completion:^(BOOL value) {
            if (value) {
                [Tools showToast:@"add success!"];
            } else {
                [Tools showToast:@"add failed!"];
            }
            [Tools hideHud];
        }];
        return;
    }
    
    if ([userDefaults boolForKey:@"NewMusicFlag"]) {
        [userDefaults setBool:NO forKey:@"NewMusicFlag"];
        NSURL *sharedContainer = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:GroupId];
        NSString *dirPath = [sharedContainer.path stringByAppendingPathComponent:@"/tmpMusic.mp3"];
        NSURL *url = [NSURL fileURLWithPath:dirPath];
        AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url options:nil];
        NSArray * formatArray =  [asset availableMetadataFormats];
        NSString *format = formatArray.firstObject;
        NSArray *metaDataArray = [asset metadataForFormat:format];
        NSMutableDictionary *dic = [NSMutableDictionary dictionary];
        dic[@"path"] = dirPath;
        for (AVMutableMetadataItem *item in metaDataArray) {
            if ([item.commonKey isEqualToString:@"artist"]) {//歌手
                dic[@"singer"] = NotNull(item.value.description);
            }
            if ([item.commonKey isEqualToString:@"title"]) {//歌名
                dic[@"name"] = NotNull(item.value.description);
            }
            if ([item.commonKey isEqualToString:@"artwork"]) {//封面
                dic[@"name"] = NotNull(item.value.description);
            }
        }
        [self performSelector:@selector(showEditView:) withObject:dic afterDelay:0.1];
    }else if ([userDefaults boolForKey:@"NewLrcFlag"]){
        [userDefaults setBool:NO forKey:@"NewLrcFlag"];
        NSURL *sharedContainer = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:GroupId];
        NSString *dirPath = [sharedContainer.path stringByAppendingPathComponent:@"/tmpLrc.lrc"];
        [self performSelector:@selector(showLrcView:) withObject:dirPath afterDelay:0.1];
    }else if ([userDefaults boolForKey:@"NewZipFlag"]){
        [userDefaults setBool:NO forKey:@"NewZipFlag"];
        NSURL *sharedContainer = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:GroupId];
        NSString *dirPath = [sharedContainer.path stringByAppendingPathComponent:@"/tmpZip.zip"];
        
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
        
    }
}

+ (void)copyMusic:(NSURL *)filePath info:(NSMutableDictionary *)info {
    if (![filePath.absoluteString hasSuffix:@".mp3"]) {
        return;
    }
    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:filePath options:nil];
    NSArray * formatArray =  [asset availableMetadataFormats];
    NSString *format = formatArray.firstObject;
    NSArray *metaDataArray = [asset metadataForFormat:format];
    info[@"path"] = StrFormat(@"%@临时文件.mp3", App.musicPath);
    for (AVMutableMetadataItem *item in metaDataArray) {
        if ([item.commonKey isEqualToString:@"artist"]) {//歌手
            info[@"singer"] = NotNull(item.value.description);
        }
        if ([item.commonKey isEqualToString:@"title"]) {//歌名
            info[@"name"] = NotNull(item.value.description);
        }
    }
    [self performSelector:@selector(showEditView:) withObject:info afterDelay:0.1];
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

+ (void)editMusic:(NSString *)musicId {
    MusicModel *music = [self getMusicWithId:musicId];
    NSMutableDictionary *info = [NSMutableDictionary dictionaryWithDictionary:@{@"name":NotNull(music.name), @"singer":NotNull(music.singer), @"title":@"编辑歌曲信息"}];
    EditMusicAlert *alert = [[EditMusicAlert alloc] initWithInfo:info];
    alert.saveBlock = ^(NSDictionary *dic) {
        music.name = dic[@"name"];
        music.singer = dic[@"singer"];
        [CacheManager saveObject:music forKey:music.idStr];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"MusicChanged" object:nil];
    };
    [alert show];
}

+ (NSArray *)getLAllSingers {
    NSArray *musics = [self getAllMusics];
    NSMutableArray *singerArr = [NSMutableArray array];
    for (MusicModel *music in musics) {
        if (music.singer.length == 0) {
            music.singer = @"未知";
        }
        if (![singerArr containsObject:music.singer]) {
            [singerArr addObject:music.singer];
        }
    }
    return [singerArr copy];
}

+ (NSArray *)getSingerMusics:(NSString *)singer {
    NSArray *musics = [self getAllMusics];
    NSMutableArray *musicIds = [NSMutableArray array];
    for (MusicModel *music in musics) {
        if (music.singer.length == 0) {
            music.singer = @"未知";
        }
        if ([music.singer isEqualToString:singer]) {
            [musicIds addObject:music.idStr];
        }
    }
    return [musicIds copy];
}

+ (NSArray *)getSongListNames {
    NSArray *arr = [CacheManager objectForKey:SongListNames];
    return arr;
}

+ (BOOL)newSongList:(NSString *)listName {
    NSArray *list = [CacheManager objectForKey:SongListNames];
    if (list.count == 0) {
        list = [NSArray array];
    }
    NSMutableArray *newArr = [NSMutableArray arrayWithArray:list];
    if ([newArr containsObject:listName]) {
        [Tools showToast:@"歌单已经存在，请重新填写歌单名称"];
        return NO;
    }else {
        [newArr addObject:listName];
        [CacheManager saveObject:newArr forKey:SongListNames];
        [Tools showToast:@"歌单新建成功"];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"SongListUpdate" object:nil];
        return YES;
    }
}

+ (void)deleteSongList:(NSString *)listName {
    NSArray *list = [CacheManager objectForKey:SongListNames];
    NSMutableArray *newArr = [NSMutableArray arrayWithArray:list];
    if ([newArr containsObject:listName]) {
        [newArr removeObject:listName];
        [CacheManager saveObject:newArr forKey:SongListNames];
        [CacheManager deleteObjectForKey:listName];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"SongListUpdate" object:nil];
        [Tools showToast:@"歌单删除成功"];
    }
}

+ (BOOL)renameSongList:(NSString *)listName newName:(NSString *)newName {
    NSArray *list = [CacheManager objectForKey:SongListNames];
    NSMutableArray *newArr = [NSMutableArray arrayWithArray:list];
    if ([newArr containsObject:newName]) {
        [Tools showToast:@"歌单名称重复，请重新填写"];
        return NO;
    }else {
        NSInteger index = [newArr indexOfObject:listName];
        [newArr replaceObjectAtIndex:index withObject:newName];
        [CacheManager saveObject:newArr forKey:SongListNames];
        
        NSArray *musicIds = [self getSongListWithName:listName];
        [CacheManager deleteObjectForKey:listName];
        [CacheManager saveObject:musicIds forKey:newName];
        
        [Tools showToast:@"歌单编辑成功"];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"SongListUpdate" object:nil];
        return YES;
    }
}

+ (NSArray *)getSongListWithName:(NSString *)listName {
    NSArray *list = [CacheManager objectForKey:listName];
    return list;
}

+ (void)addMusic:(NSString *)musicId toSongList:(NSString *)listName {
    NSArray *arr = [CacheManager objectForKey:listName];
    if ([arr containsObject:musicId]) {
        return;
    }
    NSMutableArray *arrM = [NSMutableArray arrayWithArray:arr];
    [arrM insertObject:musicId atIndex:0];
    [CacheManager saveObject:[arrM copy] forKey:listName];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"SongListUpdate" object:nil];
}

+ (void)removeMusic:(NSString *)musicId fromSongList:(NSString *)listName {
    NSArray *arr = [CacheManager objectForKey:listName];
    NSMutableArray *arrM = [NSMutableArray arrayWithArray:arr];
    [arrM removeObject:musicId];
    [CacheManager saveObject:[arrM copy] forKey:listName];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"SongListUpdate" object:nil];
}

@end
