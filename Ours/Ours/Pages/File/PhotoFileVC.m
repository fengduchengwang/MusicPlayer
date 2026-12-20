//
//  PhotoFileVC.m
//  Ours
//
//  Created by hao on 2023/5/6.
//

#import "PhotoFileVC.h"
#import "OSBaseFallLayout.h"
#import "ImageItemCell.h"
#import "RenameAlert.h"
#import "TZImageManager.h"
#import <YBImageBrowser/YBImageBrowser.h>
#import <YBImageBrowser/YBIBImageData.h>
#import <YBImageBrowser/YBIBVideoData.h>

@interface PhotoFileVC () <UICollectionViewDelegate, UICollectionViewDataSource, UIScrollViewDelegate, OSBasefallLayoutDelegate, AVAudioPlayerDelegate>
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) NSMutableArray *list;
@property (nonatomic, strong) RenameAlert *rnalert;
@property (nonatomic, copy) NSString *filePath;
@property (nonatomic, strong) AVAudioPlayer *audioPlayer;
@property (nonatomic, assign) NSInteger playingIndex;
@end

@implementation PhotoFileVC

- (void)viewDidLoad {
    [super viewDidLoad];
    if ([self.type isEqualToString:@"1"]) {
        self.title = @"photos mamager";
        self.filePath = App.imagePath;
    }else if ([self.type isEqualToString:@"2"]) {
        self.title = @"videos mamager";
        self.filePath = App.videoPath;
    }else if ([self.type isEqualToString:@"3"]) {
        self.title = @"audios mamager";
        self.filePath = App.audioPath;
    }
    [self loadData];
    self.contentView.scrollEnabled = NO;
    [self.contentView addSubview:self.collectionView];
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayback error:nil];
    [session setActive:YES error:nil];
    _playingIndex = NSNotFound;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self stopAudioPlaybackClearIndex:YES];
}

- (void)stopAudioPlaybackClearIndex:(BOOL)clearIndex {
    if (_audioPlayer.isPlaying) {
        [_audioPlayer stop];
    }
    _audioPlayer = nil;
    if (clearIndex) {
        _playingIndex = NSNotFound;
    }
    [self refreshAudioCellStates];
}

- (void)refreshAudioCellStates {
    if (![self.type isEqualToString:@"3"]) {
        return;
    }
    for (UICollectionViewCell *obj in self.collectionView.visibleCells) {
        if (![obj isKindOfClass:[ImageItemCell class]]) {
            continue;
        }
        NSIndexPath *indexPath = [self.collectionView indexPathForCell:obj];
        ImageItemCell *cell = (ImageItemCell *)obj;
        BOOL isCurrent = indexPath.item == _playingIndex;
        BOOL playing = isCurrent && _audioPlayer.isPlaying;
        [cell updateAudioPlaybackAppearance:isCurrent playing:playing isAudioList:YES];
    }
}

- (void)loadData {
    _list = [NSMutableArray array];
    NSFileManager *fm = [NSFileManager defaultManager];
    NSError *error = nil;
    NSArray *fileNames = [fm contentsOfDirectoryAtPath:self.filePath error:&error];
    if (!fileNames) {
        return;
    }
    NSMutableArray<NSDictionary *> *entries = [NSMutableArray arrayWithCapacity:fileNames.count];
    for (NSString *fileName in fileNames) {
        if ([fileName hasPrefix:@"."]) {
            continue;
        }
        NSString *fullPath = StrFormat(@"%@%@", self.filePath, fileName);
        BOOL isDir = NO;
        if (![fm fileExistsAtPath:fullPath isDirectory:&isDir] || isDir) {
            continue;
        }
        NSDictionary *attrs = [fm attributesOfItemAtPath:fullPath error:nil];
        NSDate *sortDate = attrs[NSFileModificationDate] ?: attrs[NSFileCreationDate];
        if (!sortDate) {
            sortDate = [NSDate distantPast];
        }
        [entries addObject:@{@"name": NotNull(fileName), @"date": sortDate}];
    }
    [entries sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
        return [b[@"date"] compare:a[@"date"]];
    }];
    for (NSDictionary *entry in entries) {
        [_list addObject:entry[@"name"]];
    }
}

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        OSBaseFallLayout *flowlayout = [[OSBaseFallLayout alloc] init];
        flowlayout.itemSpacing = LeftMargin;
        flowlayout.lineSpacing = LeftMargin;
        flowlayout.sectionInset = UIEdgeInsetsMake(LeftMargin, LeftMargin, LeftMargin, LeftMargin);
        flowlayout.colCount = 3;
        flowlayout.delegate = self;

        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, self.contentView.height) collectionViewLayout:flowlayout];
        _collectionView.backgroundColor = UIColor.whiteColor;
        [_collectionView registerClass:[ImageItemCell class] forCellWithReuseIdentifier:@"ImageItemCell"];
        _collectionView.dataSource = self;
        _collectionView.delegate = self;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
    return _collectionView;
}

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSString *)transPath:(NSString *)path {
    NSArray *arr = [path componentsSeparatedByString:@"."];
    if (arr.count > 0) {
        return arr[0];
    }
    return path;
}

- (UIContextMenuConfiguration *)collectionView:(UICollectionView *)collectionView contextMenuConfigurationForItemAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point  API_AVAILABLE(ios(13.0)){
    NSString *fileName = _list[indexPath.item];
    UIContextMenuConfiguration *configuration = [UIContextMenuConfiguration configurationWithIdentifier:nil previewProvider:nil actionProvider:^UIMenu * _Nullable(NSArray<UIMenuElement *> * _Nonnull suggestedActions) {
        UIAction *edit = [UIAction actionWithTitle:@"rename" image:nil identifier:nil handler:^(UIAction * _Nonnull action) {
            self.rnalert = [[RenameAlert alloc] initWithInfo:[self transPath:fileName]];
            kWeakself;
            self.rnalert.saveBlock = ^{
                [weakSelf.collectionView reloadData];
            };
            [self.rnalert show];
        }];
        UIAction *addTo = [UIAction actionWithTitle:@"delete" image:nil identifier:nil handler:^(UIAction * _Nonnull action) {
            [self deleteItem:fileName];
        }];
        NSArray *menuChildren = nil;
        if ([self.type isEqualToString:@"3"]) {
            menuChildren = @[edit, addTo];
        } else {
            UIAction *save = [UIAction actionWithTitle:@"save" image:nil identifier:nil handler:^(UIAction * _Nonnull action) {
                [self saveItemToAlbum:fileName];
            }];
            menuChildren = @[edit, save, addTo];
        }
        UIMenu *menu = [UIMenu menuWithTitle:@"" children:menuChildren];
        return menu;
    }];
    return configuration;
}

- (void)saveItemToAlbum:(NSString *)fileName {
    NSString *path = StrFormat(@"%@%@", self.filePath, fileName);
    if ([self.type isEqualToString:@"1"]) {
        UIImage *image = [UIImage imageWithContentsOfFile:path];
        if (!image) {
            [Tools showToast:@"save falied!"];
            return;
        }
        [[TZImageManager manager] savePhotoWithImage:image completion:^(PHAsset *asset, NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (error) {
                    [Tools showToast:@"save falied!"];
                } else {
                    [Tools showToast:@"save success"];
                }
            });
        }];
        return;
    }
    if ([self.type isEqualToString:@"2"]) {
        NSURL *url = [NSURL fileURLWithPath:path];
        [[TZImageManager manager] saveVideoWithUrl:url completion:^(PHAsset *asset, NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (error) {
                    [Tools showToast:@"save falied!"];
                } else {
                    [Tools showToast:@"save success"];
                }
            });
        }];
    }
}

- (void)deleteItem:(NSString *)fileName {
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:nil message:@"delete the file？" preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
    }];
    UIAlertAction *sure = [UIAlertAction actionWithTitle:@"sure" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *path = StrFormat(@"%@%@", self.filePath, fileName);
        NSError *error = nil;
        BOOL success = [[NSFileManager defaultManager] removeItemAtPath:path error:&error];
        if (success) {
            if ([fileName isEqualToString:[self playingFileName]]) {
                [self stopAudioPlaybackClearIndex:YES];
            }
            [self loadData];
            [self.collectionView reloadData];
        }else {
            [Tools showToast:@"delete falied!"];
        }
    }];
    [alertVC addAction:cancel];
    [alertVC addAction:sure];
    [VC presentViewController:alertVC animated:YES completion:nil];
}

- (NSString *)playingFileName {
    if (_playingIndex == NSNotFound || _playingIndex >= _list.count) {
        return nil;
    }
    return _list[_playingIndex];
}

- (BOOL)playAudioAtIndex:(NSInteger)index {
    if (index < 0 || index >= _list.count) {
        return NO;
    }
    NSString *path = StrFormat(@"%@%@", self.filePath, _list[index]);
    NSError *error = nil;
    AVAudioPlayer *player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:path] error:&error];
    if (error || !player) {
        NSLog(@"Error: Can't play the audio file.");
        return NO;
    }
    player.delegate = self;
    [player prepareToPlay];
    _audioPlayer = player;
    _playingIndex = index;
    [_audioPlayer play];
    return YES;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(nonnull NSIndexPath *)indexPath {
    [collectionView deselectItemAtIndexPath:indexPath animated:YES];
    if ([self.type isEqualToString:@"3"]) {
        NSInteger index = indexPath.item;
        if (index == _playingIndex && _audioPlayer) {
            if (_audioPlayer.isPlaying) {
                [_audioPlayer pause];
            } else {
                [_audioPlayer play];
            }
            [self refreshAudioCellStates];
            return;
        }
        [self stopAudioPlaybackClearIndex:YES];
        if ([self playAudioAtIndex:index]) {
            [self refreshAudioCellStates];
        }
        return;
    }
    [self showYBMediaBrowserAtIndex:indexPath.item collectionView:collectionView];
}

- (void)showYBMediaBrowserAtIndex:(NSInteger)currentIndex collectionView:(UICollectionView *)collectionView {
    NSMutableArray<id<YBIBDataProtocol>> *dataSource = [NSMutableArray arrayWithCapacity:_list.count];
    BOOL isVideo = [self.type isEqualToString:@"2"];
    for (NSInteger i = 0; i < _list.count; i++) {
        NSString *itemPath = StrFormat(@"%@%@", self.filePath, _list[i]);
        ImageItemCell *itemCell = (ImageItemCell *)[collectionView cellForItemAtIndexPath:[NSIndexPath indexPathForItem:i inSection:0]];
        UIView *projectiveView = nil;
        if (i == currentIndex && [itemCell isKindOfClass:[ImageItemCell class]]) {
            projectiveView = itemCell.image;
        }
        if (isVideo) {
            YBIBVideoData *data = [YBIBVideoData new];
            data.videoURL = [NSURL fileURLWithPath:itemPath];
            data.autoPlayCount = 0;
            data.allowSaveToPhotoAlbum = NO;
            data.projectiveView = projectiveView;
            if ([itemCell isKindOfClass:[ImageItemCell class]] && itemCell.image.image) {
                data.thumbImage = itemCell.image.image;
            }
            [dataSource addObject:data];
        } else {
            YBIBImageData *data = [YBIBImageData new];
            data.imagePath = itemPath;
            data.allowSaveToPhotoAlbum = NO;
            data.projectiveView = projectiveView;
            [dataSource addObject:data];
        }
    }
    YBImageBrowser *browser = [YBImageBrowser new];
    browser.dataSourceArray = dataSource;
    browser.currentPage = currentIndex;
    [browser show];
}

#pragma mark FlowLayoutDelegate
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(OSBaseFallLayout*)collectionViewLayout heightForWidth:(CGFloat)width atIndexPath:(NSIndexPath*)indexPath {
    return ItemCellWidth + 50;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return _list.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    ImageItemCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ImageItemCell" forIndexPath:indexPath];
    [cell loadImage:_list[indexPath.row] path:self.filePath];
    if ([self.type isEqualToString:@"3"]) {
        BOOL isCurrent = indexPath.item == _playingIndex;
        BOOL playing = isCurrent && _audioPlayer.isPlaying;
        [cell updateAudioPlaybackAppearance:isCurrent playing:playing isAudioList:YES];
    }
    return cell;
}

#pragma mark - AVAudioPlayerDelegate

- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag {
    _playingIndex = NSNotFound;
    _audioPlayer = nil;
    [self refreshAudioCellStates];
}

@end
