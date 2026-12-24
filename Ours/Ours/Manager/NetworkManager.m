//
//  NetworkManager.m
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "NetworkManager.h"
#import <AFNetworking/AFNetworking.h>
#import "SignModel.h"
#import "LoginManager.h"

@interface NetworkManager()

@property (nonatomic, strong) AFHTTPSessionManager *manager;
@property (nonatomic, strong) AFHTTPSessionManager *cloudManager;
@property (nonatomic, strong) AFHTTPSessionManager *dogManager;
@property (nonatomic, strong) NSDate *kuwoRetryDate;
@end

@implementation NetworkManager

SINGLETON_M(NetworkManager)

- (id)init{
    self = [super init];
    if (self) {
        _manager = [[AFHTTPSessionManager alloc] initWithBaseURL:nil sessionConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
        _manager.requestSerializer = [AFJSONRequestSerializer serializer];
        _manager.requestSerializer.timeoutInterval = 10;
        _manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/plain", @"text/json", @"text/javascript", @"text/html", @"application/x-javascript", nil];
        _manager.securityPolicy = [AFSecurityPolicy defaultPolicy];
        [self loadBaseHeader];
        [self loadAuthHeader];
        [self resetNetworkType];
        [self updateNetWorkStatus];
        [self cloudConfig];
        [self dogConfig];
    }
    return self;
}

- (void)cloudConfig {
    _cloudManager = [[AFHTTPSessionManager alloc] initWithBaseURL:nil sessionConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
    _cloudManager.requestSerializer = [AFJSONRequestSerializer serializer];
    _cloudManager.requestSerializer.timeoutInterval = 10;
    _cloudManager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/plain", @"text/json", @"text/javascript", @"text/html", @"application/x-javascript", nil];
    _cloudManager.responseSerializer = [AFHTTPResponseSerializer serializer];
    _cloudManager.securityPolicy = [AFSecurityPolicy defaultPolicy];
}

- (void)dogConfig {
    _dogManager = [[AFHTTPSessionManager alloc] initWithBaseURL:nil sessionConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
    _dogManager.requestSerializer = [AFJSONRequestSerializer serializer];
    _dogManager.requestSerializer.timeoutInterval = 10;
    _dogManager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/plain", @"text/json", @"text/javascript", @"text/html", @"application/x-javascript", nil];
    _dogManager.responseSerializer = [AFHTTPResponseSerializer serializer];
    _dogManager.securityPolicy = [AFSecurityPolicy defaultPolicy];
}

- (void)resetNetworkType {
    self.baseUrl = @"";
    self.h5Url = @"https://*****";
}

- (void)loadAuthHeader {
    if (App.user.isLogin) {
        SignModel *sign = [CacheManager objectForKey:@"sign"];
        [_manager.requestSerializer setValue:sign.token forHTTPHeaderField:@"token"];
        [_manager.requestSerializer setValue:sign.appId forHTTPHeaderField:@"appId"];
    }
}

- (void)loadBaseHeader {
    NSString *deviceName = [[UIDevice currentDevice] name];
    [_manager.requestSerializer setValue:NotNull([Tools base64String:deviceName]) forHTTPHeaderField:@"devType"];//设备信息
    [_manager.requestSerializer setValue:[Tools base64String:@"AppStore"] forHTTPHeaderField:@"appChannel"];//应用市场渠道
    [_manager.requestSerializer setValue:@"com.Ours.mall" forHTTPHeaderField:@"appPkgName"];//包名
    [_manager.requestSerializer setValue:NotNull([[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"]) forHTTPHeaderField:@"appVersionName"];//包版本名
    [_manager.requestSerializer setValue:@"IOS" forHTTPHeaderField:@"mobileType"];//手机类型
    [_manager.requestSerializer setValue:NotNull(App.device.ip) forHTTPHeaderField:@"ipAddr"];//ip
}

// 所有调用来自主线程，只在当前进程内记住服务端的限流状态。
static NSTimeInterval cloudRetryTime;

+ (BOOL)cloudSearchLimited {
    return NSProcessInfo.processInfo.systemUptime < cloudRetryTime;
}

+ (void)pauseCloudSearchFor:(NSTimeInterval)seconds {
    NSTimeInterval next = NSProcessInfo.processInfo.systemUptime + (seconds > 0 ? seconds : 60);
    cloudRetryTime = MAX(cloudRetryTime, next);
}

// 对单引号对象用 JSON5 解码。旧版酷我在对象外还包裹了 try / catch，不能直接截取首尾大括号。
+ (NSDictionary *)responseDictionary:(NSData *)data {
    if (![data isKindOfClass:NSData.class] || !data.length) return nil;
    NSJSONReadingOptions options = NSJSONReadingJSON5Allowed;
    id object = [NSJSONSerialization JSONObjectWithData:data options:options error:nil];
    if (object) return [object isKindOfClass:NSDictionary.class] ? object : nil;
    NSString *text = [[[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding]
                      stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!text.length) return nil;
    if ([text hasPrefix:@"try"]) {
        NSRange variable = [text rangeOfString:@"jsondata="];
        NSRange callback = [text rangeOfString:@"(jsondata)" options:NSBackwardsSearch];
        if (variable.location == NSNotFound || callback.location == NSNotFound || callback.location < NSMaxRange(variable)) return nil;
        text = [text substringWithRange:NSMakeRange(NSMaxRange(variable), callback.location - NSMaxRange(variable))];
    }
    NSRange start = [text rangeOfString:@"{"];
    NSRange end = [text rangeOfString:@"}" options:NSBackwardsSearch];
    if (start.location == NSNotFound || end.location == NSNotFound || start.location >= end.location) return nil;
    NSString *json = [text substringWithRange:NSMakeRange(start.location, NSMaxRange(end) - start.location)];
    object = [NSJSONSerialization JSONObjectWithData:[json dataUsingEncoding:NSUTF8StringEncoding] options:options error:nil];
    return [object isKindOfClass:NSDictionary.class] ? object : nil;
}

+ (NSMutableArray *)songRows:(NSData *)data kuwo:(BOOL)kuwo error:(NSError **)error {
    NSDictionary *root = [self responseDictionary:data];
    NSString *code = [root[@"code"] description];
    if ([code isEqualToString:@"405"] || [code isEqualToString:@"429"]) {
        if (error) *error = [NSError errorWithDomain:@"SongSearch" code:429 userInfo:nil];
        return nil;
    }
    id result = kuwo ? root : root[@"result"];
    id rows = [result isKindOfClass:NSDictionary.class] ? result[kuwo ? @"abslist" : @"songs"] : nil;
    if (code && ![code isEqualToString:@"200"] && ![code isEqualToString:@"0"]) {
        if (error) *error = [NSError errorWithDomain:@"SongSearch" code:code.integerValue userInfo:nil];
        return nil;
    }
    if (!rows && [result isKindOfClass:NSDictionary.class] &&
        [[result[kuwo ? @"TOTAL" : @"songCount"] description] isEqualToString:@"0"]) return [NSMutableArray array];
    NSMutableArray *songs = [NSMutableArray array];
    if ([rows isKindOfClass:NSArray.class]) {
        for (NSDictionary *row in rows) {
            if (![row isKindOfClass:NSDictionary.class]) continue;
            id title = row[kuwo ? @"SONGNAME" : @"name"];
            if ([title isKindOfClass:NSString.class] && [title length]) [songs addObject:row];
        }
        if (![rows count] || songs.count) return songs;
    }
    if (error) *error = [NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCannotParseResponse userInfo:nil];
    return nil;
}

- (void)pauseSearchForKuwo:(BOOL)kuwo response:(NSHTTPURLResponse *)http {
    NSTimeInterval delay = [http valueForHTTPHeaderField:@"Retry-After"].doubleValue;
    if (kuwo) self.kuwoRetryDate = [NSDate dateWithTimeIntervalSinceNow:delay > 0 ? delay : 60];
    else [NetworkManager pauseCloudSearchFor:delay];
}

- (NSURLSessionDataTask *)searchSongs:(NSString *)query kuwo:(BOOL)kuwo
                              success:(HttpSuccessBlock)success failure:(HttpFailureBlock)failure {
    if (kuwo ? self.kuwoRetryDate.timeIntervalSinceNow > 0 : NetworkManager.cloudSearchLimited) {
        dispatch_async(dispatch_get_main_queue(), ^{
            failure([NSError errorWithDomain:@"SongSearch" code:429 userInfo:nil]);
        });
        return nil;
    }
    AFHTTPSessionManager *manager = kuwo ? self.dogManager : self.cloudManager;
    NSString *url = kuwo ? @"https://search.kuwo.cn/r.s" : @"https://music.163.com/api/search/get/web";
    NSDictionary *params = kuwo ?
        @{@"all":query, @"ft":@"music", @"rformat":@"json", @"encoding":@"utf8", @"rn":@"20"} :
        @{@"s":query, @"type":@"1", @"offset":@"0", @"total":@"true", @"limit":@"20"};
    return [manager GET:url parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask *task, id data) {
        NSError *error = nil;
        NSMutableArray *songs = [NetworkManager songRows:data kuwo:kuwo error:&error];
        if (!songs) {
            if (error.code == 429) {
                [NSURLCache.sharedURLCache removeCachedResponseForRequest:task.originalRequest];
                [self pauseSearchForKuwo:kuwo response:(NSHTTPURLResponse *)task.response];
            }
            failure(error);
            return;
        }
        ResponseModel *response = [ResponseModel new];
        response.dataArr = songs;
        success(response);
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        NSHTTPURLResponse *http = (NSHTTPURLResponse *)task.response;
        if (http.statusCode == 429) {
            [self pauseSearchForKuwo:kuwo response:http];
            error = [NSError errorWithDomain:@"SongSearch" code:429 userInfo:nil];
        }
        failure(error);
    }];
}

- (void)dogSearchUrlPath:(NSString *)path
             params:(NSDictionary *)params
            success:(HttpSuccessBlock)success
           failure:(HttpFailureBlock)failure {
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_dogManager GET:urlString parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        NSString *str = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        ResponseModel *model = [[ResponseModel alloc] init];
        model.dataStr = str;
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        failure(error);
    }];
}

- (void)getWithPath:(NSString *)path params:(NSDictionary *)params success:(HttpSuccessBlock)success failure:(HttpFailureBlock)failure {
    [self getWithPath:path params:params success:success failure:failure showLoading:NO];
}

- (void)getWithPath:(NSString *)path params:(NSDictionary *)params success:(HttpSuccessBlock)success failure:(HttpFailureBlock)failure showLoading:(BOOL)loading {
    if (loading) {
        [Tools showHud];
    }
    __block BOOL load = loading;
//    __block NSString *pathStr = path;
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
//    _manager.responseSerializer = [AFJSONResponseSerializer serializer];
    [_manager GET:urlString parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        if (load) {
            [Tools hideHud];
        }
        if (![responseObject isKindOfClass:NSDictionary.class]) {
            if (failure) failure([NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCannotParseResponse userInfo:nil]);
            return;
        }
        NSDictionary *resDic = responseObject;
//        ResponseModel *model = [[ResponseModel alloc] initModelWithDic:resDic path:pathStr];
        ResponseModel *model = [[ResponseModel alloc] init];
        model.dataDic = [NSMutableDictionary dictionaryWithDictionary:resDic];
        if ([self managerReturnData:model]) {
            return;
        }
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if (load) {
            [Tools hideHud];
        }
        failure(error);
    }];
}

- (void)postWithPath:(NSString *)path params:(NSDictionary *)params success:(HttpSuccessBlock)success failure:(HttpFailureBlock)failure {
    [self postWithPath:path params:params success:success failure:failure showLoading:NO];
}

- (void)postWithPath:(NSString *)path params:(NSDictionary *)params success:(HttpSuccessBlock)success failure:(HttpFailureBlock)failure showLoading:(BOOL)loading {
    __block BOOL load = loading;
    __block NSString *pathStr = path;
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_manager POST:urlString parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        if (load) {
            [Tools hideHud];
        }
        if (![responseObject isKindOfClass:NSDictionary.class]) {
            if (failure) failure([NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCannotParseResponse userInfo:nil]);
            return;
        }
        NSDictionary *resDic = responseObject;
        ResponseModel *model = [[ResponseModel alloc] initModelWithDic:resDic path:pathStr];
        if ([self managerReturnData:model]) {
            return;
        }
        success(model);
        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if (load) {
            [Tools hideHud];
        }
        failure(error);
        NSLog(@"faild==%@", error);
    }];
}

- (BOOL)managerReturnData:(ResponseModel *)model {
    if (model.success) {
        if ([@[@""] containsObject:model.path]) {
            [self loginResult:model];//登录接口处理
        }
        return NO;
    }
    if ([model.code isEqualToString:@"00102019001"]) {//token失效或者为空
        [self showLoginVC];
        return YES;
    }else if ([model.code isEqualToString:@"00102019002"]) {//token登陆过期
        [Tools showToast:@"登录已过期，请重新登录" time:3];
        [self showLoginVC];
        return YES;
    }else if ([model.code isEqualToString:@"00102019003"]) {//密码修改
        [Tools showToast:@"密码已修改，请重新登录" time:3];
        [self showLoginVC];
        return YES;
    }else if ([model.code isEqualToString:@"00102011001"]) {//弹框
        [Tools showAlertTitle:nil content:model.desc btnText:@"我知道了"];
        return NO;
    }else if (!model.success) {//toast
        [Tools showToast:model.desc time:1.5];
        return NO;
    }
    return NO;
}

- (void)showLoginVC {
    [Login login:^(BOOL value) {
        
    }];
}

- (void)loginResult:(ResponseModel *)model {
    [_manager.requestSerializer setValue:model.dataDic[@"accessToken"] forHTTPHeaderField:@"token"];
    [_manager.requestSerializer setValue:model.dataDic[@"appId"] forHTTPHeaderField:@"appId"];
    
    SignModel *sign = [[SignModel alloc] init];
    sign.token = model.dataDic[@"accessToken"];
    sign.appId = model.dataDic[@"appId"];
    [CacheManager saveObject:sign forKey:@"sign"];
    
    [App.user loginUserData:model.dataDic];
}

- (void)downloadWithPath:(NSString *)path success:(HttpSuccessBlock)success failure:(HttpFailureBlock)failure progress:(HttpDownloadProgressBlock)progress {
    NSString *url = [self.baseUrl stringByAppendingPathComponent:path];
    NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:url]];
    NSURLSessionDownloadTask *downloadTask = [_manager downloadTaskWithRequest:request progress:^(NSProgress * _Nonnull downloadProgress) {
        progress(downloadProgress.fractionCompleted);
    } destination:^NSURL * _Nonnull(NSURL * _Nonnull targetPath, NSURLResponse * _Nonnull response) {
        NSString *name = [NSUUID.UUID.UUIDString stringByAppendingPathExtension:@"mp3"];
        return [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:name]];
    } completionHandler:^(NSURLResponse * _Nonnull response, NSURL * _Nullable filePath, NSError * _Nullable error) {
        if (error || !filePath || ![response.suggestedFilename.lowercaseString hasSuffix:@".mp3"]) {
            failure(error);
        } else {
            ResponseModel *model = [[ResponseModel alloc] init];
            model.filePath = filePath;
            success(model);
        }
    }];

    [downloadTask resume];
}

- (void)dogDownloadWithPath:(NSString *)path
                 success:(HttpSuccessBlock)success
                 failure:(HttpFailureBlock)failure
                   progress:(HttpDownloadProgressBlock)progress {
    NSString *url = [self.baseUrl stringByAppendingPathComponent:path];
    NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:url]];
    NSURLSessionDownloadTask *downloadTask = [_dogManager downloadTaskWithRequest:request progress:^(NSProgress * _Nonnull downloadProgress) {
        progress(downloadProgress.fractionCompleted);
    } destination:^NSURL * _Nonnull(NSURL * _Nonnull targetPath, NSURLResponse * _Nonnull response) {
        NSString *name = [NSUUID.UUID.UUIDString stringByAppendingPathExtension:@"mp3"];
        return [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:name]];
    } completionHandler:^(NSURLResponse * _Nonnull response, NSURL * _Nullable filePath, NSError * _Nullable error) {
        if (error || !filePath || ![response.suggestedFilename.lowercaseString hasSuffix:@".mp3"]) {
            failure(error);
        } else {
            ResponseModel *model = [[ResponseModel alloc] init];
            model.filePath = filePath;
            success(model);
        }
    }];

    [downloadTask resume];
}

- (void)uploadImageWithPath:(NSString *)path params:(NSDictionary *)params thumbName:(NSString *)thumbName image:(UIImage *)image success:(HttpSuccessBlock)success failure:(HttpFailureBlock)failure progress:(HttpUploadProgressBlock)progress {
    [Tools showHud];
    NSData *data = UIImageJPEGRepresentation(image, 0.5);
    __block NSString *pathStr = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_manager POST:pathStr parameters:params headers:nil constructingBodyWithBlock:^(id<AFMultipartFormData>  _Nonnull formData) {
        [formData appendPartWithFileData:data name:@"file" fileName:StrFormat(@"%@.png", thumbName) mimeType:@"image/octet-stream"];
    } progress:^(NSProgress * _Nonnull uploadProgress) {
        progress(uploadProgress.fractionCompleted);
    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        [Tools hideHud];
        if (![responseObject isKindOfClass:NSDictionary.class]) {
            if (failure) failure([NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCannotParseResponse userInfo:nil]);
            return;
        }
        NSDictionary *resDic = responseObject;
        ResponseModel *model = [[ResponseModel alloc] initModelWithDic:resDic path:pathStr];
        if (!model.success) {
            [Tools showToast:model.desc];
        }
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        [Tools hideHud];
        failure(error);
    }];
}

- (void)uploadImagesWithPath:(NSString *)path
                     params:(NSDictionary *)params
                  thumbName:(NSString *)thumbName
                  imageList:(NSMutableArray *)imageList
                    success:(HttpSuccessBlock)success
                    failure:(HttpFailureBlock)failure
                    progress:(HttpUploadProgressBlock)progress {
    [Tools showHud];
        
    __block NSString *pathStr = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_manager POST:pathStr parameters:params headers:nil constructingBodyWithBlock:^(id<AFMultipartFormData>  _Nonnull formData) {

        for (int i = 0; i < imageList.count; i++) {
            NSData *data = UIImageJPEGRepresentation(imageList[i], 0.5);
            NSLog(@"-----%@",data);
            [formData appendPartWithFileData:data name:@"file" fileName:StrFormat(@"%@.png", thumbName) mimeType:@"image/octet-stream"];
        }
    } progress:^(NSProgress * _Nonnull uploadProgress) {
        progress(uploadProgress.fractionCompleted);
    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        [Tools hideHud];
        if (![responseObject isKindOfClass:NSDictionary.class]) {
            if (failure) failure([NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCannotParseResponse userInfo:nil]);
            return;
        }
        NSDictionary *resDic = responseObject;
        ResponseModel *model = [[ResponseModel alloc] initModelWithDic:resDic path:pathStr];
        if (!model.success) {
            [Tools showToast:model.desc];
        }
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        [Tools hideHud];
        failure(error);
    }];
}

- (void)updateNetWorkStatus {
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];
    [[AFNetworkReachabilityManager sharedManager] setReachabilityStatusChangeBlock:^(AFNetworkReachabilityStatus status){
        switch (status) {
            case AFNetworkReachabilityStatusUnknown:
                self.networkStatus = NLNetworkStatusUnknown;
                break;
            case AFNetworkReachabilityStatusNotReachable:
                self.networkStatus = NLNetworkStatusUnNone;
                break;
            case AFNetworkReachabilityStatusReachableViaWWAN:
                self.networkStatus = NLNetworkStatusWAN;
                break;
            case AFNetworkReachabilityStatusReachableViaWiFi:
                self.networkStatus = NLNetworkStatusWiFi;
                break;
            default:
                break;
        }
    }];
}

- (void)clearHttpHeaders {
    NSMutableDictionary *dic = [_manager.requestSerializer valueForKey:@"mutableHTTPRequestHeaders"];
    [dic removeObjectForKey:@"token"];
    [dic removeObjectForKey:@"appId"];
    [self loadBaseHeader];
}

- (void)refreshHeaders {
    [self loadBaseHeader];
}

@end
