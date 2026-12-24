//
//  MusicManager.h
//  Ours
//
//  Created by hao on 2023/3/30.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import "MusicModel.h"

#define AllMusicIds @"AllMusicIds"
#define LikeMusicIds @"LikeMusicIds"
#define SongListNames @"SongListNames"
#define GroupId @"group.test.player.1"

NS_ASSUME_NONNULL_BEGIN

@interface MusicManager : NSObject
// 一次性修正旧版同名歌曲的文件引用，保留歌曲 ID 和音频文件。
+ (void)repairLegacyFilenamesWithCompletion:(void (^)(BOOL completed))completion;
+ (void)randomAllMusics;
+ (NSArray *)shuffledIDs:(NSArray *)ids;
+ (NSOperation *)searchIDs:(NSArray<NSString *> *)ids query:(NSString *)query completion:(void (^)(NSArray *result))completion;
+ (NSDictionary<NSString *, NSArray *> *)singerGroups;
+ (void)addMusicIDs:(NSArray *)ids toSongList:(NSString *)name;
+ (void)importFiles:(NSArray<NSDictionary *> *)items completion:(void (^)(NSUInteger count))completion;
//通过id删除歌曲
+ (void)deleteMusic:(NSString *)idStr;
//歌曲导入
+ (void)importMusic:(NSDictionary *)info;
//获取所有歌曲
+ (NSArray *)getAllMusics;
//获取所有歌曲id
+ (NSArray *)getAllMusicIds;
//通过id获取歌曲对象
+ (nullable MusicModel *)getMusicWithId:(NSString *)idString;
//通过id列表获取歌曲对象列表
+ (NSArray *)getMusicsWithIds:(NSArray *)idStrings;
//获取歌曲喜欢列表
+ (NSArray *)getLikeMusicIds;
//歌曲是否喜欢
+ (BOOL)musicIsLike:(NSString *)musicId;
//歌曲喜欢
+ (void)likeMusic:(NSString *)musicId;
//歌曲取消喜欢
+ (void)cancelLikeMusic:(NSString *)musicId;
//歌曲置顶
+ (void)likeMusicToTop:(NSString *)musicId;
//导入文件后打开app
+ (void)shareMusic;
+ (void)openLocalFile:(NSURL *)file title:(NSString *)title;
//编辑
+ (void)editMusic:(NSString *)musicId;
//下载的歌曲copy到本地
+ (void)copyMusic:(NSURL *)filePath info:(NSMutableDictionary *)info;
//通过文件导入歌词
+ (void)addLrc:(NSDictionary *)info;
//下载歌词文本导入本地
+ (BOOL)addLrcContent:(NSString *)content ids:(NSString *)musicId;
//获取所有歌手
+ (NSArray *)getLAllSingers;
//获取歌手歌曲
+ (NSArray *)getSingerMusics:(NSString *)singer;
//获取所有歌单名称
+ (NSArray *)getSongListNames;
//新建歌单
+ (BOOL)newSongList:(NSString *)listName;
//删除歌单
+ (void)deleteSongList:(NSString *)listName;
//歌单重命名
+ (BOOL)renameSongList:(NSString *)listName newName:(NSString *)newName;
//获取歌单中歌曲列表
+ (NSArray *)getSongListWithName:(NSString *)listName;
//添加歌曲到歌单
+ (void)addMusic:(NSString *)musicId toSongList:(NSString *)listName;
//移除歌单中歌曲
+ (void)removeMusic:(NSString *)musicId fromSongList:(NSString *)listName;
@end

@interface MusicManager (Artwork)
+ (void)loadCoverForID:(NSString *)musicID completion:(void (^)(UIImage * _Nullable image))completion;
@end

NS_ASSUME_NONNULL_END
