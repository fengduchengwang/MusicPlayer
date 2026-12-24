#import <XCTest/XCTest.h>
#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>
#import <objc/runtime.h>
#import "AppDelegate.h"
#import "Tools.h"
#import "DefineManager.h"
#import "AppManager.h"
#import "CacheManager.h"
#import "MusicManager.h"
#import "PlayerVC.h"
#import "LrcLine.h"
#import "LrcClient.h"
#import "LrcView.h"
#import "NetworkManager.h"
#import "SelectMusicAlert.h"
#import "HomeVC.h"
#import "LikeVC.h"
#import "UserVC.h"

@interface MusicManager (ArtworkTesting)
+ (UIImage *)coverFromMetadata:(NSArray<AVMetadataItem *> *)metadata;
@end

@interface NetworkManager (SongSearchTesting)
+ (NSMutableArray *)songRows:(NSData *)data kuwo:(BOOL)kuwo error:(NSError **)error;
@end

@interface LrcView (Testing)
@property (nonatomic, strong) LrcClient *client;
@property (nonatomic, strong) UIButton *addlrcBtn;
@property (nonatomic, copy) NSArray<LrcMatch *> *matches;
@property (nonatomic, weak) UIScrollView *results;
@property (nonatomic, weak) UILabel *statusLabel;
@property (nonatomic, weak) UISegmentedControl *sourcePicker;
- (void)cancelBtnClick;
@end

@interface SelectMusicAlert (Testing)
- (void)saveAction;
@end

// 模拟系统传来的目标秒数和本地播放器时钟，测试期间不启动音频会话。
@interface SeekEventStub : NSObject
@property (nonatomic) NSTimeInterval positionTime;
@end
@implementation SeekEventStub
- (MPRemoteCommand *)command { return MPRemoteCommandCenter.sharedCommandCenter.changePlaybackPositionCommand; }
@end

@interface PlayerClockStub : NSObject
@property (nonatomic) NSTimeInterval duration;
@property (nonatomic) NSTimeInterval currentTime;
@end
@implementation PlayerClockStub
@end

@interface PlayerVC (Testing)
- (MPRemoteCommandHandlerStatus)handleRemoteCommand:(MPRemoteCommandEvent *)event;
- (void)updateLockedScreenMusic;
+ (NSString *)trackInQueue:(NSArray *)queue relativeTo:(NSString *)track offset:(NSInteger)offset;
@end

@interface CacheManager (Testing)
+ (NSCache *)objects;
+ (NSString *)archiveDirectory;
@end

// 用标记文件单独验证路径迁移逻辑。不可解码的文件由真实播放器另测。
@interface FilenameRepairFixture : MusicManager
@end

@implementation FilenameRepairFixture
+ (BOOL)canOpenAudioAtPath:(NSString *)path {
    return [[NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil] isEqualToString:@"fixture"];
}
@end

// 所有歌词接口都在测试会话内拦截，不访问线上歌库。
@interface LyricStub : NSURLProtocol
@end

@implementation LyricStub
+ (BOOL)canInitWithRequest:(NSURLRequest *)request { return YES; }
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request { return request; }
- (void)stopLoading {}
- (void)startLoading {
    NSURL *url = self.request.URL;
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    for (NSURLQueryItem *item in [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:NO].queryItems) {
        params[item.name] = item.value;
    }
    id body = @{};
    if ([url.path isEqualToString:@"/api/search/get/web"]) {
        body = @{@"code":@405};
    } else if ([url.path isEqualToString:@"/api/v2/search"] && [params[@"q"] isEqual:@"A+B & 测试 #1"] &&
               [url.query containsString:@"%2B"]) {
        body = @[@{@"id":@40, @"trackName":@"其他", @"hasPlainLyrics":@YES},
                 @{@"id":@41, @"trackName":@"A+B & 测试 #1", @"hasSyncedLyrics":@YES},
                 @{@"id":@42, @"trackName":@"无歌词", @"instrumental":@YES},
                 @{@"id":@41, @"trackName":@"重复", @"hasSyncedLyrics":@YES}, NSNull.null];
    } else if ([url.path isEqualToString:@"/api/get/41"]) {
        body = @{@"syncedLyrics":@"[00:01]fixture", @"plainLyrics":@"plain"};
    } else if ([url.path isEqualToString:@"/api/get/40"]) {
        body = @{@"syncedLyrics":NSNull.null, @"plainLyrics":@"plain"};
    } else if ([url.path hasSuffix:@"music_search_new_platform"]) {
        body = @{@"code":@0, @"data":@{@"song":@{@"list":@[
            @{@"f":@"123|song|details", @"fsong":@"测试", @"fsinger":@"歌手"},
            @{@"f":@"|bad", @"fsong":@"无编号"},
            @{@"songmid":@"ABC", @"songname":@"直接匹配"}
        ]}}};
    } else if ([params[@"songid"] isEqual:@"123"]) {
        body = @{@"data":@[@{@"mid":@"ABC"}]};
    } else if ([params[@"songmid"] isEqual:@"ABC"]) {
        // QQ 搜索和编号查询可以成功，只有歌词正文接口要求来源页。
        BOOL valid = [url.path isEqualToString:@"/lyric/fcgi-bin/fcg_query_lyric_new.fcg"] &&
                     [[self.request valueForHTTPHeaderField:@"Referer"] isEqualToString:@"https://y.qq.com/portal/player.html"];
        body = valid ? @{@"code":@0, @"lyric":@"[00:01]qq-fixture"} : @{@"code":@(-1310)};
    }
    NSHTTPURLResponse *response = [[NSHTTPURLResponse alloc] initWithURL:url statusCode:200 HTTPVersion:@"HTTP/1.1" headerFields:nil];
    [self.client URLProtocol:self didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageNotAllowed];
    [self.client URLProtocol:self didLoadData:[NSJSONSerialization dataWithJSONObject:body options:0 error:nil]];
    [self.client URLProtocolDidFinishLoading:self];
}
@end

@interface AddMenuTestController : UserVC
@property (nonatomic, strong) UIViewController *presentedMenu;
@end

@implementation AddMenuTestController
- (void)presentViewController:(UIViewController *)controller animated:(BOOL)animated completion:(void (^)(void))completion {
    self.presentedMenu = controller;
    if (completion) completion();
}
@end

@interface PlayerTests : XCTestCase
@end

@implementation PlayerTests

- (void)testQueueWrapsInBothDirections {
    NSArray *queue = @[@"a", @"b", @"c"];
    XCTAssertEqualObjects([PlayerVC trackInQueue:queue relativeTo:@"a" offset:-1], @"c");
    XCTAssertEqualObjects([PlayerVC trackInQueue:queue relativeTo:@"c" offset:1], @"a");
    XCTAssertEqualObjects([PlayerVC trackInQueue:queue relativeTo:@"gone" offset:-1], @"c");
    XCTAssertEqualObjects([PlayerVC trackInQueue:@[@"one"] relativeTo:nil offset:1], @"one");
    XCTAssertNil([PlayerVC trackInQueue:@[] relativeTo:nil offset:-1]);
}

- (void)testAlbumCoverSkipsDamagedImagesAndDownsamplesArtwork {
    AVMutableMetadataItem *bad = [AVMutableMetadataItem metadataItem];
    bad.identifier = AVMetadataCommonIdentifierArtwork;
    bad.value = [@"broken" dataUsingEncoding:NSUTF8StringEncoding];
    AVMutableMetadataItem *artwork = [AVMutableMetadataItem metadataItem];
    artwork.identifier = AVMetadataIdentifierID3MetadataAttachedPicture;
    artwork.value = UIImagePNGRepresentation([Tools imageWithColor:UIColor.blueColor size:CGSizeMake(800, 400)]);
    XCTAssertNil([MusicManager coverFromMetadata:@[bad]]);
    UIImage *cover = [MusicManager coverFromMetadata:@[bad, artwork]];
    XCTAssertNotNil(cover);
    XCTAssertEqualWithAccuracy(cover.size.width, 384, 1);
    XCTAssertEqualWithAccuracy(cover.size.height, 192, 1);
}

- (void)testUnexpectedNetworkResponses {
    for (NSString *text in @[@"", @"false", @"{}", @"invalid)", @"other()"]) {
        NSDictionary *result = [NetworkManager responseDictionary:[text dataUsingEncoding:NSUTF8StringEncoding]];
        XCTAssertEqual(result.count, 0u);
    }
    NSData *jsonp = [@"callback({'ok':1});" dataUsingEncoding:NSUTF8StringEncoding];
    XCTAssertEqualObjects([NetworkManager responseDictionary:jsonp][@"ok"], @1);
}

- (void)testTopControlsAreBelowStatusBar {
    HomeVC *home = [HomeVC new];
    home.navigationBarHidden = YES;
    [home loadViewIfNeeded];
    UIView *search = [home valueForKey:@"searchView"];
    XCTAssertGreaterThanOrEqual(CGRectGetMinY(search.frame), TopWindow.safeAreaInsets.top);
    UIView *header = [home valueForKey:@"topView"];
    UIView *avatar = [home valueForKey:@"header"];
    XCTAssertEqualWithAccuracy(CGRectGetMinX(search.frame), CGRectGetMaxX(avatar.frame) + LeftMargin, 0.5);
    XCTAssertEqualWithAccuracy(CGRectGetMaxX(search.frame), CGRectGetWidth(header.bounds) - LeftMargin, 0.5);
    for (UIView *view in header.subviews) {
        XCTAssertFalse([view isKindOfClass:UIButton.class]);
    }
    for (BaseViewController *page in @[[LikeVC new], [UserVC new]]) {
        [page loadViewIfNeeded];
        XCTAssertGreaterThanOrEqual(CGRectGetMinY(page.navBar.leftBtn.frame), TopWindow.safeAreaInsets.top);
        XCTAssertGreaterThanOrEqual(CGRectGetMinY(page.contentView.frame), CGRectGetMaxY(page.navBar.frame));
    }
}

- (void)testUserAddButtonOffersPlaylistAndResourceBeforeOpeningEither {
    AddMenuTestController *user = [AddMenuTestController new];
    [user loadViewIfNeeded];
    UIView *list = [user valueForKey:@"customList"];
    UIButton *add = (UIButton *)list.subviews.lastObject;
    XCTAssertTrue([add isKindOfClass:UIButton.class]);
    XCTAssertEqualObjects(add.accessibilityLabel, @"添加");
    XCTAssertGreaterThanOrEqual(CGRectGetWidth(add.bounds), 44);
    XCTAssertNil(user.presentedMenu);
    [add sendActionsForControlEvents:UIControlEventTouchUpInside];
    XCTAssertTrue([user.presentedMenu isKindOfClass:UIAlertController.class]);
    if (![user.presentedMenu isKindOfClass:UIAlertController.class]) return;
    UIAlertController *menu = (UIAlertController *)user.presentedMenu;
    XCTAssertEqualObjects([menu.actions valueForKey:@"title"], (@[@"添加歌单", @"添加资源", @"取消"]));
    XCTAssertEqual(menu.actions.lastObject.style, UIAlertActionStyleCancel);
    XCTAssertEqualObjects(user.navBar.rightBtn.accessibilityLabel, @"搜索");
}

- (void)testTabScrollViewsFillScreenAndRespectBottomBar {
    UINavigationController *nav = (id)TopWindow.rootViewController;
    UITabBarController *tabs = (id)nav.viewControllers.firstObject;
    XCTAssertTrue([tabs isKindOfClass:UITabBarController.class]);
    NSUInteger original = tabs.selectedIndex;
    BOOL hidden = App.ball.hidden;
    [UIView performWithoutAnimation:^{
        for (NSUInteger i = 0; i < tabs.viewControllers.count; i++) {
            tabs.selectedIndex = i;
            BaseViewController *page = (id)tabs.selectedViewController;
            [page loadViewIfNeeded];
            [TopWindow layoutIfNeeded];
            UIScrollView *scroll = [page contentScrollViewForEdge:NSDirectionalRectEdgeBottom];
            XCTAssertNotNil(scroll);
            App.ball.hidden = YES;
            [page.view setNeedsLayout];
            [page.view layoutIfNeeded];
            CGRect frame = [scroll convertRect:scroll.bounds toView:page.view];
            XCTAssertEqualWithAccuracy(CGRectGetMaxY(frame), CGRectGetMaxY(page.view.bounds), 0.5);
            XCTAssertEqualWithAccuracy(scroll.adjustedContentInset.bottom, page.view.safeAreaInsets.bottom, 0.5);
            App.ball.hidden = NO;
            [page.view setNeedsLayout];
            [page.view layoutIfNeeded];
            CGRect disc = [App.ball convertRect:App.ball.bounds toView:page.view];
            XCTAssertLessThanOrEqual(CGRectGetMaxY(frame) - scroll.adjustedContentInset.bottom, CGRectGetMinY(disc) + 0.5);
        }
        App.ball.hidden = hidden;
        tabs.selectedIndex = original;
        [tabs.selectedViewController.view setNeedsLayout];
    }];
}

- (void)testKuwoSearchReadsWrappedAndPlainResults {
    NSString *body = @"{'abslist':[{'SONGNAME':'Test {Live}','ARTIST':'Example'},null,{'SONGNAME':'Two'}]}";
    NSString *wrapped = [NSString stringWithFormat:@"try{var jsondata=%@\n; song(jsondata);}catch(e){jsonError(e)}", body];
    for (NSString *text in @[wrapped, body]) {
        NSError *error = nil;
        NSArray *rows = [NetworkManager songRows:[text dataUsingEncoding:NSUTF8StringEncoding] kuwo:YES error:&error];
        XCTAssertNil(error);
        XCTAssertEqual(rows.count, 2u);
        XCTAssertEqualObjects(rows.firstObject[@"SONGNAME"], @"Test {Live}");
        XCTAssertEqualObjects(rows.lastObject[@"SONGNAME"], @"Two");
    }
}

- (void)testCloudSearchDistinguishesRateLimitsFromEmptyResults {
    for (NSString *text in @[@"{\"code\":405,\"message\":\"操作频繁，请稍候再试\"}", @"{\"code\":\"429\"}"]) {
        NSError *error = nil;
        XCTAssertNil([NetworkManager songRows:[text dataUsingEncoding:NSUTF8StringEncoding] kuwo:NO error:&error]);
        XCTAssertEqual(error.code, 429);
    }
    NSError *error = nil;
    NSData *empty = [@"{\"code\":200,\"result\":{\"songCount\":0}}" dataUsingEncoding:NSUTF8StringEncoding];
    XCTAssertEqualObjects([NetworkManager songRows:empty kuwo:NO error:&error], @[]);
    XCTAssertNil(error);
    NSData *data = [@"{\"code\":200,\"result\":{\"songs\":[{\"name\":\"Example\"}]}}" dataUsingEncoding:NSUTF8StringEncoding];
    NSArray *rows = [NetworkManager songRows:data kuwo:NO error:&error];
    XCTAssertEqualObjects(rows.firstObject[@"name"], @"Example");
    XCTAssertNil(error);
}

- (void)testMalformedSearchDataIsNotAnEmptyResult {
    for (NSString *text in @[@"try{var jsondata=bad;}catch(e){}", @"{}", @"{'abslist':[null,{'SONGNAME':4}]}"]) {
        NSError *error = nil;
        XCTAssertNil([NetworkManager songRows:[text dataUsingEncoding:NSUTF8StringEncoding] kuwo:YES error:&error]);
        XCTAssertEqual(error.code, NSURLErrorCannotParseResponse);
    }
}

- (void)testShuffleKeepsAllIDs {
    NSArray *ids = @[@"a", @"b", @"c", @"d"];
    for (int i = 0; i < 40; ++i) {
        NSArray *order = [MusicManager shuffledIDs:ids];
        XCTAssertEqual(ids.count, order.count);
        XCTAssertEqualObjects([NSSet setWithArray:order], [NSSet setWithArray:ids]);
    }
    XCTAssertEqualObjects([MusicManager shuffledIDs:@[]], @[]);
}

- (void)testTimestampsOffsetsRepeatedLinesAndSeeking {
    NSArray<LrcLine *> *lines = [LrcLine parse:@"[ti:test]\r\n[00:08.125][00:02.5]B\n[00:01]A\n[offset:100]\n[bad]"];
    XCTAssertEqual(lines.count, 3u);
    XCTAssertEqualObjects(lines.firstObject.word, @"A");
    XCTAssertEqualWithAccuracy(lines.lastObject.seconds, 8.025, 0.0001);
    XCTAssertEqual([LrcLine indexAtTime:0.5 lines:lines], NSNotFound);
    XCTAssertEqual([LrcLine indexAtTime:2.4 lines:lines], 1);
    XCTAssertEqual([LrcLine indexAtTime:100 lines:lines], 2);
    XCTAssertEqual([LrcLine indexAtTime:1 lines:lines], 0);
}

- (void)testEmptyMalformedAndUntimedLyrics {
    XCTAssertEqual([LrcLine parse:@"[ar:\n[00:99.5]x\n"].count, 0u);
    XCTAssertEqual([LrcLine indexAtTime:3 lines:@[]], NSNotFound);
    NSArray *plain = [LrcLine parse:@"first\nsecond"];
    XCTAssertEqual(plain.count, 2u);
    XCTAssertEqual([LrcLine indexAtTime:2 lines:plain], NSNotFound);
}

@end

// 将归档操作隔离到测试专用目录，不读写真实曲库。
@interface LibraryTests : XCTestCase
@property (nonatomic, copy) NSString *oldMusicPath;
@property (nonatomic, copy) NSString *oldLyricsPath;
@property (nonatomic, copy) NSDictionary *oldQueue;
@end

@implementation LibraryTests

static NSString *testFolder;
+ (NSString *)testArchiveDirectory { return testFolder; }

- (void)swapArchiveDirectory {
    [CacheManager.objects removeAllObjects];
    method_exchangeImplementations(class_getClassMethod(CacheManager.class, @selector(archiveDirectory)),
                                   class_getClassMethod(self.class, @selector(testArchiveDirectory)));
}

- (void)setUp {
    [super setUp];
    testFolder = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
    [NSFileManager.defaultManager createDirectoryAtPath:testFolder withIntermediateDirectories:YES attributes:nil error:nil];
    [self swapArchiveDirectory];
    self.oldMusicPath = App.musicPath;
    self.oldLyricsPath = App.lrcPath;
    self.oldQueue = [NSUserDefaults.standardUserDefaults dictionaryForKey:@"PlayerQueue"];
    App.musicPath = [testFolder stringByAppendingPathComponent:@"music"];
    App.lrcPath = [testFolder stringByAppendingPathComponent:@"lyrics"];
    for (NSString *folder in @[App.musicPath, App.lrcPath]) {
        XCTAssertTrue([NSFileManager.defaultManager createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:nil error:nil]);
    }
}

- (void)tearDown {
    [self swapArchiveDirectory];
    App.musicPath = self.oldMusicPath;
    App.lrcPath = self.oldLyricsPath;
    [NSUserDefaults.standardUserDefaults setObject:self.oldQueue forKey:@"PlayerQueue"];
    [PlayVC restoreQueue];
    [NSFileManager.defaultManager removeItemAtPath:testFolder error:nil];
    [super tearDown];
}

- (NSString *)prepareUnavailableTrack {
    MusicModel *model = [MusicModel new];
    model.idStr = @"unavailable";
    model.name = @"不可播放的歌曲";
    model.filename = @"broken.mp3";
    model.lrcname = @"unavailable.lrc";
    XCTAssertTrue([CacheManager saveObject:model forKey:model.idStr]);
    XCTAssertTrue([CacheManager saveObject:@[model.idStr] forKey:AllMusicIds]);
    XCTAssertTrue([CacheManager saveObject:@[model.idStr] forKey:LikeMusicIds]);
    XCTAssertTrue([CacheManager saveObject:@[@"测试歌单"] forKey:SongListNames]);
    XCTAssertTrue([CacheManager saveObject:@[model.idStr] forKey:@"测试歌单"]);
    [NSUserDefaults.standardUserDefaults setObject:@{@"source":@"Home", @"track":model.idStr} forKey:@"PlayerQueue"];
    [PlayVC restoreQueue];
    return [App.musicPath stringByAppendingPathComponent:model.filename];
}

- (PlayerClockStub *)prepareRemoteSeek {
    [self prepareUnavailableTrack];
    PlayerClockStub *clock = [PlayerClockStub new];
    clock.duration = 180;
    [PlayVC setValue:clock forKey:@"player"];
    [PlayVC updateLockedScreenMusic];
    [self addTeardownBlock:^{
        [PlayVC setValue:@NO forKey:@"isPlaying"];
        [PlayVC setValue:nil forKey:@"player"];
        [PlayVC updateLockedScreenMusic];
    }];
    return clock;
}

- (MPRemoteCommandHandlerStatus)simulateRemoteSeek:(NSTimeInterval)seconds {
    SeekEventStub *event = [SeekEventStub new];
    event.positionTime = seconds;
    return [PlayVC handleRemoteCommand:(id)event];
}

- (void)testRemoteSeekUpdatesLockScreenWithoutChangingPlayState {
    PlayerClockStub *clock = [self prepareRemoteSeek];
    XCTAssertTrue(MPRemoteCommandCenter.sharedCommandCenter.changePlaybackPositionCommand.enabled);
    for (NSNumber *playing in @[@NO, @YES]) {
        [PlayVC setValue:playing forKey:@"isPlaying"];
        NSTimeInterval target = playing.boolValue ? 84.5 : 36.25;
        XCTAssertEqual([self simulateRemoteSeek:target], MPRemoteCommandHandlerStatusSuccess);
        XCTAssertEqualWithAccuracy(clock.currentTime, target, 0.001);
        XCTAssertEqual(PlayVC.isPlaying, playing.boolValue);
        NSDictionary *info = MPNowPlayingInfoCenter.defaultCenter.nowPlayingInfo;
        XCTAssertEqualObjects(info[MPMediaItemPropertyPlaybackDuration], @180);
        XCTAssertEqualObjects(info[MPNowPlayingInfoPropertyElapsedPlaybackTime], @(target));
        XCTAssertEqualObjects(info[MPNowPlayingInfoPropertyPlaybackRate], playing);
    }
}

- (void)testRemoteSeekBoundsAndUnavailablePlayer {
    [self prepareUnavailableTrack];
    XCTAssertFalse(MPRemoteCommandCenter.sharedCommandCenter.changePlaybackPositionCommand.enabled);
    XCTAssertEqual([self simulateRemoteSeek:42], MPRemoteCommandHandlerStatusNoActionableNowPlayingItem);
    PlayerClockStub *clock = [self prepareRemoteSeek];
    XCTAssertEqual([self simulateRemoteSeek:250], MPRemoteCommandHandlerStatusSuccess);
    XCTAssertEqual(clock.currentTime, 180);
    XCTAssertEqual([self simulateRemoteSeek:NAN], MPRemoteCommandHandlerStatusCommandFailed);
    XCTAssertEqual(clock.currentTime, 180);
    XCTAssertEqual([self simulateRemoteSeek:-10], MPRemoteCommandHandlerStatusSuccess);
    XCTAssertEqual(clock.currentTime, 0);
    clock.duration = 0;
    [PlayVC updateLockedScreenMusic];
    XCTAssertFalse(MPRemoteCommandCenter.sharedCommandCenter.changePlaybackPositionCommand.enabled);
    XCTAssertEqual([self simulateRemoteSeek:10], MPRemoteCommandHandlerStatusNoActionableNowPlayingItem);
}

- (void)checkDeletionOfUnavailableTrack {
    HomeVC *home = [HomeVC new];
    [home loadViewIfNeeded];
    XCTAssertEqualObjects([home valueForKey:@"playList"], @[@"unavailable"]);
    XCTAssertEqualObjects(PlayVC.playingMusic, @"unavailable");
    [MusicManager deleteMusic:@"unavailable"];
    XCTAssertEqualObjects([home valueForKey:@"playList"], @[]);
    XCTAssertNil(PlayVC.playingMusic);
    XCTAssertEqualObjects(PlayVC.musicIds, @[]);
    XCTAssertFalse(PlayVC.isPlaying);
    [CacheManager.objects removeAllObjects];
    XCTAssertEqualObjects(MusicManager.getAllMusicIds, @[]);
    XCTAssertEqualObjects(MusicManager.getLikeMusicIds, @[]);
    XCTAssertEqualObjects([MusicManager getSongListWithName:@"测试歌单"], @[]);
    XCTAssertNil([CacheManager objectForKey:@"unavailable"]);
    [PlayVC restoreQueue];
    XCTAssertNil(PlayVC.playingMusic);
    XCTAssertNoThrow([MusicManager deleteMusic:@"unavailable"]);
}

- (void)testDeleteTrackWithMissingAudio {
    NSString *path = [self prepareUnavailableTrack];
    XCTAssertFalse([NSFileManager.defaultManager fileExistsAtPath:path]);
    [self checkDeletionOfUnavailableTrack];
}

- (void)testDeleteTrackWithCorruptAudio {
    NSString *path = [self prepareUnavailableTrack];
    NSString *lyrics = [App.lrcPath stringByAppendingPathComponent:@"unavailable.lrc"];
    for (NSString *file in @[path, lyrics]) {
        XCTAssertTrue([@"invalid" writeToFile:file atomically:YES encoding:NSUTF8StringEncoding error:nil]);
    }
    [self checkDeletionOfUnavailableTrack];
    XCTAssertFalse([NSFileManager.defaultManager fileExistsAtPath:path]);
    XCTAssertFalse([NSFileManager.defaultManager fileExistsAtPath:lyrics]);
}

- (void)testDeleteTrackWithMissingMetadata {
    [self prepareUnavailableTrack];
    [CacheManager deleteObjectForKey:@"unavailable"];
    [self checkDeletionOfUnavailableTrack];
}

- (void)testDeleteTrackWhenAudioPathIsADirectory {
    NSString *path = [self prepareUnavailableTrack];
    XCTAssertTrue([NSFileManager.defaultManager createDirectoryAtPath:path withIntermediateDirectories:NO attributes:nil error:nil]);
    NSString *marker = [path stringByAppendingPathComponent:@"preserve"];
    XCTAssertTrue([@"keep" writeToFile:marker atomically:YES encoding:NSUTF8StringEncoding error:nil]);
    [self checkDeletionOfUnavailableTrack];
    XCTAssertTrue([NSFileManager.defaultManager fileExistsAtPath:marker]);
}

- (void)testDeletionPreservesOtherTracksAndSharedLyrics {
    [self prepareUnavailableTrack];
    MusicModel *broken = [[MusicManager getMusicWithId:@"unavailable"] copy];
    broken.lrcname = @"shared.lrc";
    MusicModel *other = [broken copy];
    other.idStr = @"other";
    other.filename = @"other.mp3";
    NSString *lyrics = [App.lrcPath stringByAppendingPathComponent:other.lrcname];
    NSString *audio = [App.musicPath stringByAppendingPathComponent:other.filename];
    for (NSString *path in @[lyrics, audio]) {
        XCTAssertTrue([@"keep" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil]);
    }
    XCTAssertTrue([CacheManager saveObject:broken forKey:broken.idStr]);
    XCTAssertTrue([CacheManager saveObject:other forKey:other.idStr]);
    NSArray *ids = @[broken.idStr, other.idStr];
    for (NSString *key in @[AllMusicIds, LikeMusicIds, @"测试歌单"]) {
        XCTAssertTrue([CacheManager saveObject:ids forKey:key]);
    }
    [NSUserDefaults.standardUserDefaults setObject:@{@"source":@"Custom", @"name":@"测试歌单",
        @"track":broken.idStr, @"ids":ids} forKey:@"PlayerQueue"];
    [PlayVC restoreQueue];
    [MusicManager deleteMusic:broken.idStr];
    [CacheManager.objects removeAllObjects];
    [PlayVC restoreQueue];
    XCTAssertEqualObjects(MusicManager.getAllMusicIds, @[other.idStr]);
    XCTAssertEqualObjects(MusicManager.getLikeMusicIds, @[other.idStr]);
    XCTAssertEqualObjects([MusicManager getSongListWithName:@"测试歌单"], @[other.idStr]);
    XCTAssertEqualObjects(PlayVC.musicIds, @[other.idStr]);
    XCTAssertEqualObjects(PlayVC.playingMusic, other.idStr);
    XCTAssertFalse(PlayVC.isPlaying);
    XCTAssertTrue([NSFileManager.defaultManager fileExistsAtPath:lyrics]);
    XCTAssertTrue([NSFileManager.defaultManager fileExistsAtPath:audio]);
}

- (void)testFailedIndexWritePreservesFilesAndReferences {
    NSString *path = [self prepareUnavailableTrack];
    XCTAssertTrue([@"keep" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil]);
    // 用目录占住测试索引的写入位置，强制原子替换失败。
    NSString *index = [testFolder stringByAppendingPathComponent:@"AllMusicIds.plist"];
    NSFileManager *files = NSFileManager.defaultManager;
    XCTAssertTrue([files removeItemAtPath:index error:nil]);
    XCTAssertTrue([files createDirectoryAtPath:index withIntermediateDirectories:NO attributes:nil error:nil]);
    XCTAssertEqualObjects(MusicManager.getAllMusicIds, @[@"unavailable"]);
    [MusicManager deleteMusic:@"unavailable"];
    XCTAssertTrue([files fileExistsAtPath:path]);
    XCTAssertNotNil([MusicManager getMusicWithId:@"unavailable"]);
    XCTAssertEqualObjects(PlayVC.playingMusic, @"unavailable");
    XCTAssertEqualObjects(MusicManager.getLikeMusicIds, @[@"unavailable"]);
    XCTAssertEqualObjects([MusicManager getSongListWithName:@"测试歌单"], @[@"unavailable"]);
}

- (void)saveTrack:(NSString *)key filename:(NSString *)filename {
    MusicModel *model = [MusicModel new];
    model.idStr = key;
    model.filename = filename;
    model.name = @"编辑后的歌名";
    model.singer = @"编辑后的歌手";
    model.lrcname = @"keep.lrc";
    XCTAssertTrue([CacheManager saveObject:model forKey:key]);
}

- (void)createFixture:(NSString *)name {
    NSString *path = [App.musicPath stringByAppendingPathComponent:name];
    XCTAssertTrue([@"fixture" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil]);
}

- (void)runRepair:(Class)manager {
    XCTestExpectation *done = [self expectationWithDescription:@"修复旧版路径"];
    [manager repairLegacyFilenamesWithCompletion:^(BOOL completed) {
        XCTAssertTrue(NSThread.isMainThread);
        XCTAssertTrue(completed);
        [done fulfill];
    }];
    [self waitForExpectationsWithTimeout:5 handler:nil];
    [CacheManager.objects removeAllObjects];
}

- (void)testTrackWithoutEmbeddedArtUsesLegacyArtistImage {
    NSString *track = NSUUID.UUID.UUIDString;
    [self saveTrack:track filename:@"coverless.mp3"];
    [self createFixture:@"coverless.mp3"];
    NSString *artist = [MusicManager getMusicWithId:track].singer;
    NSString *key = [@"SingerName" stringByAppendingString:artist];
    UIImage *image = [Tools imageWithColor:UIColor.blueColor size:CGSizeMake(32, 32)];
    NSData *archive = [NSKeyedArchiver archivedDataWithRootObject:image requiringSecureCoding:NO error:nil];
    NSString *path = [testFolder stringByAppendingPathComponent:[key stringByAppendingString:@".plist"]];
    XCTAssertTrue([archive writeToFile:path atomically:YES]);
    XCTestExpectation *done = [self expectationWithDescription:@"本地歌手头像"];
    [MusicManager loadCoverForID:track completion:^(UIImage *cover) {
        XCTAssertTrue(NSThread.isMainThread);
        XCTAssertNotNil(cover);
        XCTAssertEqual(cover.size.width, image.size.width);
        [done fulfill];
    }];
    [self waitForExpectationsWithTimeout:5 handler:nil];
}

- (void)testRepairPersistsAndPreservesMetadataAndLists {
    [self saveTrack:@"first" filename:@"旧歌名.mp3"];
    [self saveTrack:@"second" filename:@"旧歌名.mp3-A.B"];
    [self createFixture:@"旧歌名.mp3"];
    [self createFixture:@"旧歌名-A.B.mp3"];
    NSArray *ids = @[@"first", @"second"];
    [CacheManager saveObject:ids forKey:AllMusicIds];
    [CacheManager saveObject:@[@"second"] forKey:LikeMusicIds];
    [CacheManager saveObject:@[@"列表"] forKey:SongListNames];
    [CacheManager saveObject:ids forKey:@"列表"];

    [self runRepair:FilenameRepairFixture.class];
    [self runRepair:FilenameRepairFixture.class];
    MusicModel *model = [MusicManager getMusicWithId:@"second"];
    XCTAssertEqualObjects(model.filename, @"旧歌名-A.B.mp3");
    XCTAssertEqualObjects(model.singer, @"编辑后的歌手");
    XCTAssertEqualObjects(model.name, @"编辑后的歌名");
    XCTAssertEqualObjects(model.lrcname, @"keep.lrc");
    XCTAssertEqualObjects([MusicManager getMusicWithId:@"first"].filename, @"旧歌名.mp3");
    XCTAssertEqualObjects(MusicManager.getAllMusicIds, ids);
    XCTAssertEqualObjects(MusicManager.getLikeMusicIds, @[@"second"]);
    XCTAssertEqualObjects([MusicManager getSongListWithName:@"列表"], ids);
    XCTAssertTrue([NSFileManager.defaultManager fileExistsAtPath:[App.musicPath stringByAppendingPathComponent:model.filename]]);
}

- (void)testRepairSkipsExistingMissingAndSharedPaths {
    NSDictionary *names = @{@"keep":@"song.mp3-A", @"missing":@"gone.mp3-B", @"owner":@"used-C.mp3",
                            @"conflict":@"used.mp3-C", @"one":@"dup.mp3-D", @"two":@"dup.mp3-D"};
    for (NSString *key in names) [self saveTrack:key filename:names[key]];
    [CacheManager saveObject:names.allKeys forKey:AllMusicIds];
    for (NSString *file in @[@"song.mp3-A", @"song-A.mp3", @"used-C.mp3", @"dup-D.mp3"]) {
        [self createFixture:file];
    }
    [self runRepair:FilenameRepairFixture.class];
    for (NSString *key in names) XCTAssertEqualObjects([MusicManager getMusicWithId:key].filename, names[key]);
}

- (void)testRepairRejectsUndecodableFile {
    [self saveTrack:@"bad" filename:@"bad.mp3-A"];
    [self createFixture:@"bad-A.mp3"];
    [CacheManager saveObject:@[@"bad"] forKey:AllMusicIds];
    [self runRepair:MusicManager.class];
    XCTAssertEqualObjects([MusicManager getMusicWithId:@"bad"].filename, @"bad.mp3-A");
}

- (LrcClient *)stubClient {
    NSURLSessionConfiguration *config = NSURLSessionConfiguration.ephemeralSessionConfiguration;
    config.protocolClasses = @[LyricStub.class];
    NSURLSession *session = [NSURLSession sessionWithConfiguration:config];
    [self addTeardownBlock:^{ [session invalidateAndCancel]; }];
    return [[LrcClient alloc] initWithSession:session];
}

- (LrcView *)openSearchWithStub {
    [self prepareUnavailableTrack];
    MusicModel *model = [[MusicManager getMusicWithId:@"unavailable"] copy];
    model.name = @"A+B & 测试 #1";
    [CacheManager saveObject:model forKey:model.idStr];
    LrcView *view = [[LrcView alloc] initWithFrame:TopWindow.bounds];
    view.client = [self stubClient];
    [TopWindow addSubview:view];
    [self addTeardownBlock:^{ [view cancelBtnClick]; [view removeFromSuperview]; }];
    [view.addlrcBtn sendActionsForControlEvents:UIControlEventTouchUpInside];
    [self expectationForPredicate:[NSPredicate predicateWithBlock:^BOOL(LrcView *v, NSDictionary *bindings) {
        return v.matches.count == 2;
    }] evaluatedWithObject:view handler:nil];
    [self waitForExpectationsWithTimeout:4 handler:nil];
    XCTAssertEqual(view.sourcePicker.selectedSegmentIndex, LrcSourceLibrary);
    return view;
}

- (void)testLyricFallbackEscapingRankingAndPersistence {
    LrcView *view = [self openSearchWithStub];
    XCTAssertEqualObjects(view.matches.firstObject.identifier, @"41");
    [self expectationForNotification:@"LyricsUpdated" object:nil handler:nil];
    for (UIView *child in view.results.subviews) {
        if ([child isKindOfClass:UIButton.class] && child.tag == 0) {
            [(UIButton *)child sendActionsForControlEvents:UIControlEventTouchUpInside];
            break;
        }
    }
    [self waitForExpectationsWithTimeout:3 handler:nil];
    [CacheManager.objects removeAllObjects];
    MusicModel *model = [MusicManager getMusicWithId:@"unavailable"];
    LrcLine *line = [LrcLine lrcLinesWithFileName:model.lrcname].firstObject;
    XCTAssertEqualObjects(line.word, @"fixture");
}

- (void)testLyricCancelDoesNotOverwriteSong {
    LrcView *view = [self openSearchWithStub];
    XCTestExpectation *noSave = [self expectationForNotification:@"LyricsUpdated" object:nil handler:nil];
    noSave.inverted = YES;
    for (UIView *child in view.results.subviews) {
        if ([child isKindOfClass:UIButton.class] && child.tag == 0) {
            [(UIButton *)child sendActionsForControlEvents:UIControlEventTouchUpInside];
            break;
        }
    }
    [view cancelBtnClick];
    [self waitForExpectationsWithTimeout:0.3 handler:nil];
    XCTAssertFalse([NSFileManager.defaultManager fileExistsAtPath:[App.lrcPath stringByAppendingPathComponent:@"unavailable.lrc"]]);
}

- (void)testChangingSongWithoutLyricsDiscardsOldSearch {
    LrcView *view = [self openSearchWithStub];
    [self saveTrack:@"other" filename:@"other.mp3"];
    [CacheManager saveObject:@[@"other"] forKey:AllMusicIds];
    [PlayVC restoreQueue];
    XCTAssertEqualObjects(PlayVC.playingMusic, @"other");
    XCTAssertNil(view.matches);
    XCTAssertFalse([NSFileManager.defaultManager fileExistsAtPath:[App.lrcPath stringByAppendingPathComponent:@"other.lrc"]]);
}

- (void)testUnsyncedLyricSelection {
    LrcView *view = [self openSearchWithStub];
    LrcMatch *plain = view.matches.lastObject;
    XCTAssertFalse(plain.synced);
    XCTestExpectation *done = [self expectationWithDescription:@"纯文本歌词"];
    [view.client fetchText:plain completion:^(NSString *text, NSError *error) {
        XCTAssertNil(error);
        XCTAssertEqualObjects(text, @"plain");
        [done fulfill];
    }];
    [self waitForExpectationsWithTimeout:3 handler:nil];
}

- (void)testSelectingQQResultSavesTimedLyrics {
    LrcView *view = [self openSearchWithStub];
    view.sourcePicker.selectedSegmentIndex = LrcSourceQQ;
    [view.sourcePicker sendActionsForControlEvents:UIControlEventValueChanged];
    [self expectationForPredicate:[NSPredicate predicateWithBlock:^BOOL(LrcView *v, NSDictionary *bindings) {
        return v.matches.count && v.matches.firstObject.source == LrcSourceQQ;
    }] evaluatedWithObject:view handler:nil];
    [self waitForExpectationsWithTimeout:3 handler:nil];
    [self expectationForNotification:@"LyricsUpdated" object:nil handler:nil];
    for (UIView *child in view.results.subviews) {
        if ([child isKindOfClass:UIButton.class] && child.tag == 0) {
            [(UIButton *)child sendActionsForControlEvents:UIControlEventTouchUpInside];
            break;
        }
    }
    [self waitForExpectationsWithTimeout:3 handler:nil];
    [CacheManager.objects removeAllObjects];
    MusicModel *model = [MusicManager getMusicWithId:@"unavailable"];
    LrcLine *line = [LrcLine lrcLinesWithFileName:model.lrcname].firstObject;
    XCTAssertEqualObjects(line.word, @"qq-fixture");
    XCTAssertEqualWithAccuracy(line.seconds, 1, 0.001);
}

- (void)testQQStringIDAndDirectMID {
    LrcClient *client = [self stubClient];
    XCTestExpectation *done = [self expectationWithDescription:@"两种 QQ 编号均可解析"];
    [client search:@"测试" source:LrcSourceQQ completion:^(NSArray<LrcMatch *> *matches, NSError *error) {
        XCTAssertNil(error);
        XCTAssertEqual(matches.count, 2u);
        XCTAssertEqualObjects(matches.firstObject.identifier, @"123");
        [client fetchText:matches.firstObject completion:^(NSString *text, NSError *error) {
            XCTAssertNil(error);
            XCTAssertEqualObjects(text, @"[00:01]qq-fixture");
            [client fetchText:matches.lastObject completion:^(NSString *text, NSError *error) {
                XCTAssertNil(error);
                XCTAssertEqualObjects(text, @"[00:01]qq-fixture");
                [done fulfill];
            }];
        }];
    }];
    [self waitForExpectationsWithTimeout:3 handler:nil];
}

- (void)testLyricRateLimitIsNotAnEmptyResult {
    LrcClient *client = [self stubClient];
    XCTestExpectation *done = [self expectationWithDescription:@"识别接口限流"];
    [client search:@"test" source:LrcSourceCloud completion:^(NSArray *matches, NSError *error) {
        XCTAssertEqual(error.code, 429);
        [done fulfill];
    }];
    [self waitForExpectationsWithTimeout:3 handler:nil];
    XCTAssertNotNil(client);
}

- (void)testLegacyArchiveAndAtomicUpdates {
    MusicModel *model = [MusicModel new];
    model.idStr = @"fixture";
    model.name = @"Test";
    model.filename = @"fixture.mp3";
    NSData *legacy = [NSKeyedArchiver archivedDataWithRootObject:model requiringSecureCoding:NO error:nil];
    [legacy writeToFile:[testFolder stringByAppendingPathComponent:@"fixture.plist"] atomically:YES];
    XCTAssertEqualObjects([MusicManager getMusicWithId:@"fixture"].name, @"Test");
    model.name = @"Edited";
    XCTAssertTrue([CacheManager saveObject:model forKey:model.idStr]);
    XCTAssertEqualObjects([MusicManager getMusicWithId:@"fixture"].name, @"Edited");
    [CacheManager.objects removeAllObjects];
    XCTAssertEqualObjects([MusicManager getMusicWithId:@"fixture"].name, @"Edited");
    XCTAssertFalse([CacheManager saveObject:model forKey:@"../invalid"]);
    [CacheManager deleteObjectForKey:@"fixture"];
    XCTAssertNil([MusicManager getMusicWithId:@"fixture"]);
}

- (void)testMixedCaseSearchMissingRecordsAndUnknownArtist {
    MusicModel *model = [MusicModel new];
    model.name = @"Alpha";
    model.idStr = @"test";
    model.filename = @"test.mp3";
    [CacheManager saveObject:model forKey:model.idStr];
    NSArray *ids = @[@"gone", @"test"];
    [CacheManager saveObject:ids forKey:AllMusicIds];
    XCTAssertEqual(MusicManager.getAllMusics.count, 1u);
    XCTAssertEqualObjects(MusicManager.singerGroups[@"未知"], @[@"test"]);
    XCTestExpectation *done = [self expectationWithDescription:@"search"];
    [MusicManager searchIDs:ids query:@" ALP " completion:^(NSArray *result) {
        XCTAssertTrue(NSThread.isMainThread);
        XCTAssertEqualObjects(result, @[@"test"]);
        [done fulfill];
    }];
    [self waitForExpectationsWithTimeout:3 handler:nil];
}

- (void)testLegacyPlaylistRenameBulkAddCollisionAndDeletion {
    [CacheManager saveObject:@[@"a", @"b", @"c"] forKey:AllMusicIds];
    [CacheManager saveObject:@[@"旧歌单"] forKey:SongListNames];
    [CacheManager saveObject:@[@"a"] forKey:@"旧歌单"];
    XCTAssertEqualObjects([MusicManager getSongListWithName:@"旧歌单"], @[@"a"]);
    XCTAssertFalse([MusicManager renameSongList:@"missing" newName:@"x"]);
    XCTAssertTrue([MusicManager renameSongList:@"旧歌单" newName:AllMusicIds]);
    [MusicManager addMusicIDs:@[@"b", @"b", @"gone", @"a"] toSongList:AllMusicIds];
    [CacheManager.objects removeAllObjects];
    XCTAssertEqualObjects([MusicManager getSongListWithName:AllMusicIds], (@[@"b", @"a"]));
    XCTAssertEqualObjects(MusicManager.getAllMusicIds, (@[@"a", @"b", @"c"]));
    [MusicManager deleteSongList:AllMusicIds];
    XCTAssertEqual(MusicManager.getSongListNames.count, 0u);
    XCTAssertEqual(MusicManager.getAllMusicIds.count, 3u);
}

- (void)testUnselectedLyricsDoNotSave {
    SelectMusicAlert *alert = [[SelectMusicAlert alloc] initWithPath:@"unused"];
    alert.saveBlock = ^(NSDictionary *info) { XCTFail(@"No song selected"); };
    XCTAssertNoThrow([alert saveAction]);
}

- (void)testInvalidImportDoesNotChangeIndex {
    NSString *path = [testFolder stringByAppendingPathComponent:@"broken.mp3"];
    [@"invalid" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
    XCTestExpectation *done = [self expectationWithDescription:@"check invalid import"];
    [MusicManager importFiles:@[@{@"name":@"test", @"path":path}] completion:^(NSUInteger count) {
        XCTAssertEqual(count, 0u);
        XCTAssertEqual(MusicManager.getAllMusicIds.count, 0u);
        [done fulfill];
    }];
    [self waitForExpectationsWithTimeout:5 handler:nil];
}

- (void)testRepeatedFavoriteDoesNotDuplicateAndCanMoveToTop {
    for (NSString *key in @[@"one", @"two"]) {
        MusicModel *model = [MusicModel new];
        model.idStr = key;
        model.filename = [key stringByAppendingPathExtension:@"mp3"];
        [CacheManager saveObject:model forKey:key];
        [MusicManager likeMusic:key];
        [MusicManager likeMusic:key];
    }
    XCTAssertEqualObjects(MusicManager.getLikeMusicIds, (@[@"two", @"one"]));
    [MusicManager likeMusicToTop:@"one"];
    XCTAssertEqualObjects(MusicManager.getLikeMusicIds, (@[@"one", @"two"]));
    [MusicManager cancelLikeMusic:@"one"];
    XCTAssertFalse([MusicManager musicIsLike:@"one"]);
}

- (void)testLargeLibrarySearchCancellation {
    NSMutableArray *ids = [NSMutableArray array];
    for (NSUInteger i = 0; i < 1000; i++) {
        MusicModel *model = [MusicModel new];
        model.idStr = @(i).stringValue;
        model.name = i % 5 ? @"普通条目" : @"匹配条目";
        model.filename = [model.idStr stringByAppendingPathExtension:@"mp3"];
        [CacheManager.objects setObject:model forKey:model.idStr];
        [ids addObject:model.idStr];
    }
    NSOperation *stale = [MusicManager searchIDs:ids query:@"条目" completion:^(NSArray *ids) {
        XCTFail(@"Previous search should have been cancelled");
    }];
    [stale cancel];
    XCTestExpectation *done = [self expectationWithDescription:@"Only the latest query is displayed"];
    [MusicManager searchIDs:ids query:@"匹配" completion:^(NSArray *matches) {
        XCTAssertEqual(matches.count, 200u);
        XCTAssertEqualObjects(matches.firstObject, @"0");
        XCTAssertEqualObjects(matches.lastObject, @"995");
        [done fulfill];
    }];
    [self waitForExpectationsWithTimeout:5 handler:nil];
}

- (void)testCorruptRecordAndImageRoundTrip {
    NSString *path = [testFolder stringByAppendingPathComponent:@"broken.plist"];
    [@"broken" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
    XCTAssertNil([CacheManager objectForKey:@"broken"]);
    UIImage *image = [Tools imageWithColor:UIColor.blueColor size:CGSizeMake(10, 10)];
    XCTAssertTrue([CacheManager saveObject:image forKey:@"Image"]);
    XCTAssertTrue([[CacheManager objectForKey:@"Image"] isKindOfClass:UIImage.class]);
}

@end
