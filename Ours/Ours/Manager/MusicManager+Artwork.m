#import "MusicManager.h"
#import <AudioToolbox/AudioToolbox.h>
#import <ImageIO/ImageIO.h>

typedef void (^CoverCompletion)(UIImage *image);

@implementation MusicManager (Artwork)

// 列表、悬浮窗和锁屏共用缩略图，解析大图时直接下采样。
+ (UIImage *)embeddedCover:(NSURL *)url {
    AudioFileID file = NULL;
    if (AudioFileOpenURL((__bridge CFURLRef)url, kAudioFileReadPermission, 0, &file) != noErr) return nil;
    CFDataRef data = NULL;
    UInt32 size = sizeof(data);
    AudioFileGetProperty(file, kAudioFilePropertyAlbumArtwork, &size, &data);
    AudioFileClose(file);
    if (!data) return nil;
    CGImageSourceRef source = CGImageSourceCreateWithData(data, NULL);
    CFRelease(data);
    if (!source) return nil;
    NSDictionary *options = @{(__bridge NSString *)kCGImageSourceCreateThumbnailFromImageAlways:@YES,
                              (__bridge NSString *)kCGImageSourceThumbnailMaxPixelSize:@384,
                              (__bridge NSString *)kCGImageSourceCreateThumbnailWithTransform:@YES,
                              (__bridge NSString *)kCGImageSourceShouldCacheImmediately:@YES};
    CGImageRef thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, (__bridge CFDictionaryRef)options);
    CFRelease(source);
    if (!thumbnail) return nil;
    UIImage *image = [UIImage imageWithCGImage:thumbnail];
    CGImageRelease(thumbnail);
    return image;
}

// 等待列表只在主线程读写。同一歌手或歌曲同时出现时只发起一次加载。
+ (void)coverForKey:(NSString *)key loader:(void (^)(CoverCompletion))loader completion:(CoverCompletion)completion {
    static NSCache *cache;
    static NSMutableDictionary *requests;
    if (!cache) {
        cache = [NSCache new];
        cache.totalCostLimit = 24 * 1024 * 1024;
        cache.countLimit = 300;
        requests = [NSMutableDictionary dictionary];
    }
    id result = [cache objectForKey:key];
    if ([result isKindOfClass:UIImage.class]) { completion(result); return; }
    if ([result isKindOfClass:NSDate.class] && [result timeIntervalSinceNow] > 0) { completion(nil); return; }
    if (requests[key]) {
        [requests[key] addObject:[completion copy]];
        return;
    }
    requests[key] = [NSMutableArray arrayWithObject:[completion copy]];
    loader(^(UIImage *image) {
        if (image) {
            NSUInteger cost = CGImageGetBytesPerRow(image.CGImage) * CGImageGetHeight(image.CGImage);
            [cache setObject:image forKey:key cost:cost];
        } else {
            [cache setObject:[NSDate dateWithTimeIntervalSinceNow:60] forKey:key];
        }
        NSArray *callbacks = requests[key];
        [requests removeObjectForKey:key];
        for (CoverCompletion block in callbacks) block(image);
    });
}

+ (void)artistCover:(NSString *)artist completion:(CoverCompletion)completion {
    NSString *key = [@"SingerName" stringByAppendingString:artist];
    [self coverForKey:key loader:^(CoverCompletion finish) {
        NSURLComponents *components = [NSURLComponents componentsWithString:@"https://music.163.com/api/search/get/web"];
        components.queryItems = @[[NSURLQueryItem queryItemWithName:@"s" value:artist],
                                  [NSURLQueryItem queryItemWithName:@"type" value:@"100"]];
        NSURLRequest *request = [NSURLRequest requestWithURL:components.URL cachePolicy:NSURLRequestReturnCacheDataElseLoad timeoutInterval:8];
        [[NSURLSession.sharedSession dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            id root = data.length ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
            id result = [root isKindOfClass:NSDictionary.class] ? root[@"result"] : nil;
            id artists = [result isKindOfClass:NSDictionary.class] ? result[@"artists"] : nil;
            id first = [artists isKindOfClass:NSArray.class] ? [artists firstObject] : nil;
            id path = [first isKindOfClass:NSDictionary.class] ? first[@"picUrl"] : nil;
            NSURL *url = [path isKindOfClass:NSString.class] ? [NSURL URLWithString:path] : nil;
            dispatch_async(dispatch_get_main_queue(), ^{
                if (!url.host.length || ![@[@"https", @"http"] containsObject:url.scheme.lowercaseString]) {
                    finish(nil);
                    return;
                }
                NSDictionary *context = @{SDWebImageContextImageThumbnailPixelSize:[NSValue valueWithCGSize:CGSizeMake(384, 384)]};
                [SDWebImageManager.sharedManager loadImageWithURL:url options:SDWebImageLowPriority context:context
                    progress:nil completed:^(UIImage *image, NSData *bytes, NSError *err, SDImageCacheType type, BOOL done, NSURL *imageURL) {
                        if (done) finish(image);
                    }];
            });
        }] resume];
    } completion:completion];
}

+ (void)loadCoverForID:(NSString *)musicID completion:(CoverCompletion)completion {
    MusicModel *model = [self getMusicWithId:musicID];
    if (!model) { completion(nil); return; }
    static NSOperationQueue *queue;
    if (!queue) {
        queue = [NSOperationQueue new];
        queue.maxConcurrentOperationCount = 2;
        queue.qualityOfService = NSQualityOfServiceUtility;
    }
    NSString *key = [NSString stringWithFormat:@"track:%@:%@", musicID, model.singer];
    NSURL *url = [NSURL fileURLWithPath:[App.musicPath stringByAppendingPathComponent:model.filename]];
    [self coverForKey:key loader:^(CoverCompletion finish) {
        [queue addOperationWithBlock:^{
            UIImage *cover = [self embeddedCover:url];
            if (!cover && model.singer.length) {
                id saved = [CacheManager objectForKey:[@"SingerName" stringByAppendingString:model.singer]];
                if ([saved isKindOfClass:UIImage.class]) cover = saved;
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                if (cover || !model.singer.length) finish(cover);
                else [self artistCover:model.singer completion:finish];
            });
        }];
    } completion:completion];
}

@end
