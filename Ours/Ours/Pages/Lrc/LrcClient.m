#import "LrcClient.h"
#import "NetworkManager.h"

static NSString * const QQLyricURL = @"https://c.y.qq.com/lyric/fcgi-bin/fcg_query_lyric_new.fcg";

@interface LrcMatch ()
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *artist;
@property (nonatomic, copy) NSString *identifier;
@property (nonatomic) LrcSource source;
@property (nonatomic) BOOL synced;
@property (nonatomic) BOOL needsMid;
@end

@implementation LrcMatch
@end

@interface LrcClient ()
@property (nonatomic, strong) NSURLSession *session;
@property (nonatomic, strong) NSURLSessionDataTask *task;
@property (nonatomic) NSUInteger generation;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSDate *> *retryDates;
@end

@implementation LrcClient

static NSString *textValue(id value) {
    if ([value isKindOfClass:NSNumber.class]) return [value stringValue];
    if (![value isKindOfClass:NSString.class]) return nil;
    NSString *text = [value stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    return text.length ? text : nil;
}

static BOOL flag(id value) {
    return [value respondsToSelector:@selector(boolValue)] && [value boolValue];
}

static NSError *sourceError(NSInteger code) {
    NSString *message = code == 429 ? @"请求频繁，请稍后再试或切换来源" : @"歌词来源暂时不可用，请切换来源";
    return [NSError errorWithDomain:@"LrcClient" code:code userInfo:@{NSLocalizedDescriptionKey:message}];
}

- (instancetype)initWithSession:(NSURLSession *)session {
    if ((self = [super init])) {
        _session = session;
        _retryDates = [NSMutableDictionary dictionary];
    }
    return self;
}

- (void)cancel {
    self.generation++;
    [self.task cancel];
    self.task = nil;
}

- (void)request:(NSString *)path params:(NSDictionary *)params source:(LrcSource)source
     completion:(void (^)(id json, NSError *error))completion {
    [self cancel];
    NSUInteger generation = self.generation;
    NSURLComponents *url = [NSURLComponents componentsWithString:path];
    NSString *host = url.host;
    BOOL cloudSearch = self.session == NSURLSession.sharedSession && source == LrcSourceCloud &&
                       [url.path isEqualToString:@"/api/search/get/web"];
    if ((cloudSearch && NetworkManager.cloudSearchLimited) || self.retryDates[host].timeIntervalSinceNow > 0) {
        completion(nil, sourceError(429));
        return;
    }
    if (params.count) {
        NSMutableArray *items = [NSMutableArray array];
        for (NSString *name in params) [items addObject:[NSURLQueryItem queryItemWithName:name value:params[name]]];
        url.queryItems = items;
        // 部分服务会把参数中的加号当空格。
        url.percentEncodedQuery = [url.percentEncodedQuery stringByReplacingOccurrencesOfString:@"+" withString:@"%2B"];
    }
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url.URL];
    request.timeoutInterval = 7;
    if (source == LrcSourceQQ && [path isEqualToString:QQLyricURL]) {
        // QQ 的歌词正文接口缺少来源页时会返回业务码 -1310。
        [request setValue:@"https://y.qq.com/portal/player.html" forHTTPHeaderField:@"Referer"];
    } else if (source == LrcSourceLibrary) {
        NSString *version = [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"1.0";
        NSString *agent = [NSString stringWithFormat:@"MusicPlayer v%@ (https://github.com/fengduchengwang/MusicPlayer)", version];
        [request setValue:agent forHTTPHeaderField:@"User-Agent"];
    }
    __weak typeof(self) weakSelf = self;
    self.task = [self.session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
        NSInteger status = http.statusCode;
        id json = data.length ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        if (!json && source == LrcSourceQQ) json = [NetworkManager responseDictionary:data];
        NSError *failure = error;
        if (!failure && (status < 200 || status >= 300)) failure = sourceError(status);
        if (!failure && [json isKindOfClass:NSDictionary.class]) {
            NSString *code = textValue(json[@"code"]);
            if ([code isEqualToString:@"405"] || [code isEqualToString:@"429"]) failure = sourceError(429);
            else if (code && ![code isEqualToString:@"200"] && ![code isEqualToString:@"0"]) failure = sourceError(code.integerValue);
        } else if (!failure && ![json isKindOfClass:NSArray.class]) {
            failure = sourceError(NSURLErrorCannotParseResponse);
        }
        NSTimeInterval wait = [http valueForHTTPHeaderField:@"Retry-After"].doubleValue;
        dispatch_async(dispatch_get_main_queue(), ^{
            LrcClient *client = weakSelf;
            if (!client) return;
            if (cloudSearch && failure.code == 429) {
                [NSURLCache.sharedURLCache removeCachedResponseForRequest:request];
                [NetworkManager pauseCloudSearchFor:wait];
            } else if (failure.code == 429 || (failure && wait > 0)) {
                client.retryDates[host] = [NSDate dateWithTimeIntervalSinceNow:(wait > 0 ? wait : 30) + arc4random_uniform(500) / 1000.0];
            }
            if (client.generation != generation) return;
            client.task = nil;
            completion(json, failure);
        });
    }];
    [self.task resume];
}

+ (NSArray<LrcMatch *> *)matches:(NSArray *)rows source:(LrcSource)source {
    NSMutableArray *results = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    for (NSDictionary *row in rows) {
        if (![row isKindOfClass:NSDictionary.class]) continue;
        LrcMatch *match = [LrcMatch new];
        match.source = source;
        if (source == LrcSourceLibrary) {
            match.synced = flag(row[@"hasSyncedLyrics"]);
            if (flag(row[@"instrumental"]) || (!match.synced && !flag(row[@"hasPlainLyrics"]))) continue;
            match.title = textValue(row[@"trackName"]);
            match.artist = textValue(row[@"artistName"]);
            match.identifier = textValue(row[@"id"]);
        } else {
            BOOL qq = source == LrcSourceQQ;
            match.title = qq ? (textValue(row[@"fsong"]) ?: textValue(row[@"songname"])) : textValue(row[@"name"]);
            id artists = qq ? row[@"singer"] : (row[@"artists"] ?: row[@"ar"]);
            id first = [artists isKindOfClass:NSArray.class] ? [artists firstObject] : nil;
            if ([first isKindOfClass:NSDictionary.class]) match.artist = textValue(first[@"name"]);
            if (qq) {
                match.artist = match.artist ?: textValue(row[@"fsinger"]);
                match.identifier = textValue(row[@"songmid"]) ?: textValue(row[@"mid"]);
                if (!match.identifier) {
                    // 旧版 f 是以竖线分隔的字符串，首段是数字歌曲 ID。
                    NSString *legacy = [textValue(row[@"f"]) componentsSeparatedByString:@"|"].firstObject;
                    match.identifier = textValue(row[@"songid"]) ?: textValue(legacy);
                    match.needsMid = YES;
                }
            } else match.identifier = textValue(row[@"id"]);
        }
        if (!match.title.length || !match.identifier.length || [seen containsObject:match.identifier]) continue;
        if ((source != LrcSourceQQ || match.needsMid) &&
            [match.identifier rangeOfCharacterFromSet:NSCharacterSet.decimalDigitCharacterSet.invertedSet].location != NSNotFound) continue;
        [seen addObject:match.identifier];
        [results addObject:match];
    }
    return results;
}

- (void)search:(NSString *)title source:(LrcSource)source completion:(void (^)(NSArray<LrcMatch *> *, NSError *))completion {
    NSString *path;
    NSDictionary *params;
    switch (source) {
        case LrcSourceCloud:
            path = @"https://music.163.com/api/search/get/web";
            params = @{@"s":title, @"type":@"1", @"offset":@"0", @"limit":@"20", @"total":@"true"};
            break;
        case LrcSourceQQ:
            path = @"https://c.y.qq.com/soso/fcgi-bin/music_search_new_platform";
            params = @{@"w":title, @"p":@"1", @"n":@"20", @"format":@"json", @"t":@"0"};
            break;
        case LrcSourceLibrary:
            path = @"https://lrclib.net/api/v2/search";
            params = @{@"q":title};
            break;
    }
    [self request:path params:params source:source completion:^(id json, NSError *error) {
        if (error) { completion(nil, error); return; }
        id rows = json;
        if (source != LrcSourceLibrary) {
            NSDictionary *root = [json isKindOfClass:NSDictionary.class] ? json : nil;
            id container = source == LrcSourceQQ ? root[@"data"] : root[@"result"];
            if (source == LrcSourceQQ && [container isKindOfClass:NSDictionary.class]) container = container[@"song"];
            rows = [container isKindOfClass:NSDictionary.class] ? container[source == LrcSourceQQ ? @"list" : @"songs"] : nil;
            if (!rows && [container isKindOfClass:NSDictionary.class] && [container[@"songCount"] isEqual:@0]) rows = @[];
        }
        if (![rows isKindOfClass:NSArray.class]) { completion(nil, sourceError(NSURLErrorCannotParseResponse)); return; }
        completion([LrcClient matches:rows source:source], nil);
    }];
}

- (void)fetchText:(LrcMatch *)match completion:(void (^)(NSString *, NSError *))completion {
    if (match.needsMid) {
        __weak typeof(self) weakSelf = self;
        [self request:@"https://c.y.qq.com/v8/fcg-bin/fcg_play_single_song.fcg"
               params:@{@"songid":match.identifier, @"format":@"json", @"tpl":@"yqq_song_detail"} source:LrcSourceQQ
           completion:^(id json, NSError *error) {
            id songs = [json isKindOfClass:NSDictionary.class] ? json[@"data"] : nil;
            id first = [songs isKindOfClass:NSArray.class] ? [songs firstObject] : nil;
            NSString *mid = [first isKindOfClass:NSDictionary.class] ? textValue(first[@"mid"]) : nil;
            if (error || !mid) { completion(nil, error ?: sourceError(NSURLErrorCannotParseResponse)); return; }
            match.identifier = mid;
            match.needsMid = NO;
            [weakSelf fetchText:match completion:completion];
        }];
        return;
    }
    NSString *path;
    NSDictionary *params = nil;
    switch (match.source) {
        case LrcSourceCloud:
            path = @"https://music.163.com/api/song/media";
            params = @{@"id":match.identifier};
            break;
        case LrcSourceQQ:
            path = QQLyricURL;
            params = @{@"songmid":match.identifier, @"format":@"json", @"nobase64":@"1"};
            break;
        case LrcSourceLibrary:
            path = [@"https://lrclib.net/api/get/" stringByAppendingString:match.identifier];
            break;
    }
    [self request:path params:params source:match.source completion:^(id json, NSError *error) {
        if (error) { completion(nil, error); return; }
        if (![json isKindOfClass:NSDictionary.class]) { completion(nil, sourceError(NSURLErrorCannotParseResponse)); return; }
        id content = json[@"lyric"];
        if (match.source == LrcSourceLibrary) {
            content = textValue(json[@"syncedLyrics"]) ?: json[@"plainLyrics"];
        } else if (!content && [json[@"lrc"] isKindOfClass:NSDictionary.class]) {
            content = json[@"lrc"][@"lyric"];
        }
        completion([content isKindOfClass:NSString.class] ? textValue(content) : nil, nil);
    }];
}

@end
