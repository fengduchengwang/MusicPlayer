#import "MusicManager.h"
#import "NetworkManager.h"
#import <AVFoundation/AVFoundation.h>
#import <ImageIO/ImageIO.h>

typedef void (^CoverCompletion)(UIImage *image);

@implementation MusicManager (Artwork)

// 列表、悬浮窗和锁屏共用缩略图，读取 MP3 的 ID3 封面并直接下采样。
+ (UIImage *)coverFromMetadata:(NSArray<AVMetadataItem *> *)metadata {
    for (AVMetadataItem *item in metadata) {
        if (![item.commonKey isEqualToString:AVMetadataCommonKeyArtwork]) continue;
        NSData *data = item.dataValue;
        if (!data.length) continue;
        CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)data, NULL);
        if (!source) continue;
        NSDictionary *options = @{(__bridge NSString *)kCGImageSourceCreateThumbnailFromImageAlways:@YES,
                                  (__bridge NSString *)kCGImageSourceThumbnailMaxPixelSize:@384,
                                  (__bridge NSString *)kCGImageSourceCreateThumbnailWithTransform:@YES,
                                  (__bridge NSString *)kCGImageSourceShouldCacheImmediately:@YES};
        CGImageRef thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, (__bridge CFDictionaryRef)options);
        CFRelease(source);
        if (!thumbnail) continue;
        UIImage *image = [UIImage imageWithCGImage:thumbnail];
        CGImageRelease(thumbnail);
        return image;
    }
    return nil;
}

+ (UIImage *)embeddedCover:(NSURL *)url {
    // 仅在后台队列读取所有格式的元数据。AudioFile 的 AlbumArtwork 会漏掉 MP3 封面。
    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url options:nil];
    return [self coverFromMetadata:asset.metadata];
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
        if (NetworkManager.cloudSearchLimited) { finish(nil); return; }
        NSURLComponents *components = [NSURLComponents componentsWithString:@"https://music.163.com/api/search/get/web"];
        components.queryItems = @[[NSURLQueryItem queryItemWithName:@"s" value:artist],
                                  [NSURLQueryItem queryItemWithName:@"type" value:@"100"]];
        NSURLRequest *request = [NSURLRequest requestWithURL:components.URL cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:8];
        [[NSURLSession.sharedSession dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            id root = data.length ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
            id result = [root isKindOfClass:NSDictionary.class] ? root[@"result"] : nil;
            id artists = [result isKindOfClass:NSDictionary.class] ? result[@"artists"] : nil;
            id first = [artists isKindOfClass:NSArray.class] ? [artists firstObject] : nil;
            id path = [first isKindOfClass:NSDictionary.class] ? first[@"picUrl"] : nil;
            NSURL *url = [path isKindOfClass:NSString.class] ? [NSURL URLWithString:path] : nil;
            dispatch_async(dispatch_get_main_queue(), ^{
                NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
                NSString *code = [root isKindOfClass:NSDictionary.class] ? [root[@"code"] description] : nil;
                if (http.statusCode == 429 || [code isEqual:@"405"] || [code isEqual:@"429"]) {
                    [NSURLCache.sharedURLCache removeCachedResponseForRequest:request];
                    [NetworkManager pauseCloudSearchFor:[http valueForHTTPHeaderField:@"Retry-After"].doubleValue];
                    finish(nil);
                    return;
                }
                if (!url.host.length || ![@[@"https", @"http"] containsObject:url.scheme.lowercaseString]) {
                    finish(nil);
                    return;
                }
                NSDictionary *context = @{SDWebImageContextImageThumbnailPixelSize:[NSValue valueWithCGSize:CGSizeMake(384, 384)]};
                [SDWebImageManager.sharedManager loadImageWithURL:url options:SDWebImageLowPriority context:context
                    progress:nil completed:^(UIImage *image, NSData *bytes, NSError *err, SDImageCacheType type, BOOL done, NSURL *imageURL) {
                        if (!done) return;
                        // 以歌手名缓存缩略图，下次无需先联网查询图片地址。
                        if (image) [SDImageCache.sharedImageCache storeImage:image forKey:key completion:nil];
                        finish(image);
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
                NSString *artistKey = [@"SingerName" stringByAppendingString:model.singer];
                id saved = [CacheManager objectForKey:artistKey];
                cover = [saved isKindOfClass:UIImage.class] ? saved : [SDImageCache.sharedImageCache imageFromCacheForKey:artistKey];
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                if (cover || !model.singer.length) finish(cover);
                else [self artistCover:model.singer completion:finish];
            });
        }];
    } completion:completion];
}

@end
