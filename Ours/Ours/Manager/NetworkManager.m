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
@property (nonatomic, strong) AFHTTPSessionManager *musicManager;
@property (nonatomic, strong) AFHTTPSessionManager *cloudManager;
@property (nonatomic, strong) AFHTTPSessionManager *dogManager;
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
        [self musicConfig];
        [self cloudConfig];
        [self dogConfig];
    }
    return self;
}

- (void)musicConfig {
    _musicManager = [[AFHTTPSessionManager alloc] initWithBaseURL:nil sessionConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
    _musicManager.requestSerializer = [AFJSONRequestSerializer serializer];
    _musicManager.requestSerializer.timeoutInterval = 10;
    _musicManager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/plain", @"text/json", @"text/javascript", @"text/html", @"application/x-javascript", nil];
    _musicManager.responseSerializer = [AFHTTPResponseSerializer serializer];
    _musicManager.securityPolicy = [AFSecurityPolicy defaultPolicy];
    [_musicManager.requestSerializer setValue:@"https://y.qq.com/portal/player.html" forHTTPHeaderField:@"Referer"];//ip
}

- (void)cloudConfig {
    _cloudManager = [[AFHTTPSessionManager alloc] initWithBaseURL:nil sessionConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
    _cloudManager.requestSerializer = [AFJSONRequestSerializer serializer];
    _cloudManager.requestSerializer.timeoutInterval = 10;
    _cloudManager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/plain", @"text/json", @"text/javascript", @"text/html", @"application/x-javascript", nil];
    _cloudManager.responseSerializer = [AFHTTPResponseSerializer serializer];
    _cloudManager.securityPolicy = [AFSecurityPolicy defaultPolicy];
    [_cloudManager.requestSerializer setValue:@"http://music.163.com" forHTTPHeaderField:@"Referer"];//ip
    [_cloudManager.requestSerializer setValue:@"music.163.com" forHTTPHeaderField:@"Host"];//ip
}

- (void)dogConfig {
    _dogManager = [[AFHTTPSessionManager alloc] initWithBaseURL:nil sessionConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
    _dogManager.requestSerializer = [AFJSONRequestSerializer serializer];
    _dogManager.requestSerializer.timeoutInterval = 10;
    _dogManager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/plain", @"text/json", @"text/javascript", @"text/html", @"application/x-javascript", nil];
    _dogManager.responseSerializer = [AFHTTPResponseSerializer serializer];
    _dogManager.securityPolicy = [AFSecurityPolicy defaultPolicy];
//    [_dogManager.requestSerializer setValue:@"http://music.163.com" forHTTPHeaderField:@"Referer"];//ip
    [_dogManager.requestSerializer setValue:@"search.kuwo.cn" forHTTPHeaderField:@"Host"];//ip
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

- (void)searchPath:(NSString *)path
             params:(NSDictionary *)params
            success:(HttpSuccessBlock)success
           failure:(HttpFailureBlock)failure {
    [_cloudManager.requestSerializer setValue:@"Mozilla/5.0" forHTTPHeaderField:@"user-agent"];//ip
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_cloudManager GET:urlString parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        NSString *str = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        NSDictionary *dic = [Tools dictionaryWithJsonString:str];
        NSArray *arr = dic[@"result"][@"songs"];
        ResponseModel *model = [[ResponseModel alloc] init];
        model.dataArr = [NSMutableArray arrayWithArray:arr];
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        failure(error);
    }];
}

- (void)dogSearchPath:(NSString *)path
             params:(NSDictionary *)params
            success:(HttpSuccessBlock)success
           failure:(HttpFailureBlock)failure {
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_dogManager GET:urlString parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        NSString *str = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        str = [str substringFromIndex:17];
        str = [str substringToIndex:str.length - 41];
        str = [str stringByReplacingOccurrencesOfString:@"'" withString:@"\""];
        NSDictionary *dic = [Tools dictionaryWithJsonString:str];
        NSArray *arr = dic[@"abslist"];
        ResponseModel *model = [[ResponseModel alloc] init];
        model.dataArr = [NSMutableArray arrayWithArray:arr];
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        failure(error);
    }];
}

- (void)dogSearchUrlPath:(NSString *)path
             params:(NSDictionary *)params
            success:(HttpSuccessBlock)success
           failure:(HttpFailureBlock)failure {
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_dogManager.requestSerializer setValue:@"antiserver.kuwo.cn" forHTTPHeaderField:@"Host"];//ip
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

- (void)getMusicListWithPath:(NSString *)path params:(NSDictionary *)params success:(HttpSuccessBlock)success failure:(HttpFailureBlock)failure {
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_musicManager GET:urlString parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        NSString *str = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        str = [str substringFromIndex:9];
        str = [str substringToIndex:str.length - 1];
        NSDictionary *dic = [Tools dictionaryWithJsonString:str];
        NSArray *arr = dic[@"data"][@"song"][@"list"];
        ResponseModel *model = [[ResponseModel alloc] init];
        model.dataArr = [NSMutableArray arrayWithArray:arr];
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        failure(error);
    }];
}

- (void)getMidPath:(NSString *)path
             params:(NSDictionary *)params
            success:(HttpSuccessBlock)success
               failure:(HttpFailureBlock)failure {
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_musicManager GET:urlString parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        NSString *str = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        str = [str substringFromIndex:23];
        str = [str substringToIndex:str.length - 1];
        NSDictionary *dic = [Tools dictionaryWithJsonString:str];
        ResponseModel *model = [[ResponseModel alloc] init];
        model.dataDic = [NSMutableDictionary dictionaryWithDictionary:dic];
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        failure(error);
    }];
}

- (void)getLrcWithPath:(NSString *)path
             params:(NSDictionary *)params
            success:(HttpSuccessBlock)success
               failure:(HttpFailureBlock)failure {
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_musicManager GET:urlString parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        NSString *str = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        NSDictionary *dic = [Tools dictionaryWithJsonString:str];
        ResponseModel *model = [[ResponseModel alloc] init];
        model.dataDic = [NSMutableDictionary dictionaryWithDictionary:dic];
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        failure(error);
    }];
}

- (void)getCloudLrcWithPath:(NSString *)path
             params:(NSDictionary *)params
            success:(HttpSuccessBlock)success
               failure:(HttpFailureBlock)failure {
    NSString *urlString = [Tools urlZhEncode:[self.baseUrl stringByAppendingPathComponent:path]];
    [_cloudManager GET:urlString parameters:params headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        NSString *str = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        NSDictionary *dic = [Tools dictionaryWithJsonString:str];
        ResponseModel *model = [[ResponseModel alloc] init];
        model.dataDic = [NSMutableDictionary dictionaryWithDictionary:dic];
        success(model);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        failure(error);
    }];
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
        NSDictionary *resDic = (NSDictionary *)responseObject;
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
        NSDictionary *resDic = (NSDictionary *)responseObject;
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
        NSString *toPath = StrFormat(@"%@临时文件.mp3", App.musicPath);
        NSError *error = nil;
        [[NSFileManager defaultManager] removeItemAtPath:toPath error:&error];
        NSURL *url = [NSURL fileURLWithPath:toPath];
        return url;
    } completionHandler:^(NSURLResponse * _Nonnull response, NSURL * _Nullable filePath, NSError * _Nullable error) {
        if (![response.suggestedFilename hasSuffix:@".mp3"]) {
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
        NSString *toPath = StrFormat(@"%@临时文件.mp3", App.musicPath);
        NSError *error = nil;
        [[NSFileManager defaultManager] removeItemAtPath:toPath error:&error];
        NSURL *url = [NSURL fileURLWithPath:toPath];
        return url;
    } completionHandler:^(NSURLResponse * _Nonnull response, NSURL * _Nullable filePath, NSError * _Nullable error) {
        if (![response.suggestedFilename hasSuffix:@".mp3"]) {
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
        NSDictionary *resDic = (NSDictionary *)responseObject;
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
        NSDictionary *resDic = (NSDictionary *)responseObject;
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
                self.networkStatus = NLNetworkStatusUnNone;
                break;
            case AFNetworkReachabilityStatusNotReachable:
                self.networkStatus = NLNetworkStatusUnknown;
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
