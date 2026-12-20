//
//  CustomShareVC.m
//  share
//
//  Created by hao on 2023/4/8.
//

#import "CustomShareVC.h"

#define GroupId @"group.test.player.2"

@interface CustomShareVC ()
@property (nonatomic, strong) UIButton *postBtn;
@end

@implementation CustomShareVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    [self loadUI];
}

- (void)cancelBtnClick {
    [self.extensionContext cancelRequestWithError:[NSError errorWithDomain:@"CustomShareError" code:NSUserCancelledError userInfo:nil]];
}

- (void)loadUI {
    UIButton *cancelBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    cancelBtn.titleLabel.font = [UIFont systemFontOfSize:18];
    cancelBtn.backgroundColor = UIColor.whiteColor;
    [cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    [cancelBtn setTitleColor:[UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1] forState:UIControlStateNormal];
    cancelBtn.frame = CGRectMake(10, 10, 50, 30);
    [cancelBtn addTarget:self action:@selector(cancelBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:cancelBtn];
    
    _postBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _postBtn.titleLabel.font = [UIFont systemFontOfSize:18];
    _postBtn.backgroundColor = UIColor.whiteColor;
    [_postBtn setTitle:@"copy" forState:UIControlStateNormal];
    [_postBtn setTitleColor:[UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1] forState:UIControlStateNormal];
    _postBtn.frame = CGRectMake(100, self.view.frame.size.height/2, self.view.frame.size.width - 200, 50);
    [_postBtn addTarget:self action:@selector(didSelectPost) forControlEvents:UIControlEventTouchUpInside];
    _postBtn.layer.cornerRadius = 25;
    _postBtn.layer.borderColor = [UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1].CGColor;
    _postBtn.layer.borderWidth = 1;
//    [self.view addSubview:_postBtn];
    
    
    UIButton *openBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    openBtn.titleLabel.font = [UIFont systemFontOfSize:18];
    openBtn.backgroundColor = UIColor.whiteColor;
    [openBtn setTitle:@"打开豪哥的播放器" forState:UIControlStateNormal];
    [openBtn setTitleColor:[UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1] forState:UIControlStateNormal];
    openBtn.frame = CGRectMake(100, self.view.frame.size.height/2 + 60, self.view.frame.size.width - 200, 50);
    [openBtn addTarget:self action:@selector(didSelectPost) forControlEvents:UIControlEventTouchUpInside];
    openBtn.layer.cornerRadius = 25;
    openBtn.layer.borderColor = [UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1].CGColor;
    openBtn.layer.borderWidth = 1;
    [self.view addSubview:openBtn];
}

- (void)didSelectPost {
    [self.extensionContext.inputItems enumerateObjectsUsingBlock:^(NSExtensionItem * _Nonnull extItem, NSUInteger idx, BOOL * _Nonnull stop) {
        [extItem.attachments enumerateObjectsUsingBlock:^(NSItemProvider * _Nonnull itemProvider, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([itemProvider hasItemConformingToTypeIdentifier:@"public.audio"]) {
                
                [itemProvider loadItemForTypeIdentifier:@"public.audio" options:nil completionHandler:^(__kindof id<NSSecureCoding>  _Nullable item, NSError * _Null_unspecified error) {
                    if ([(NSObject *)item isKindOfClass:[NSURL class]]) {
                        NSURL *url = (NSURL*)item;
                        NSLog(@"%@",url.lastPathComponent);
                        NSURL *sharedContainer = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:GroupId];
                        NSString *dirPath = [sharedContainer.path stringByAppendingPathComponent:[NSString stringWithFormat:@"/tmpAudio.%@", url.path.pathExtension]];
                        [[NSFileManager defaultManager] removeItemAtPath:dirPath error:nil];
                        NSError *error;
                        BOOL success = [[NSFileManager defaultManager] copyItemAtURL:url toURL:[NSURL fileURLWithPath:dirPath] error:&error];
                        if (success) {
                            NSUserDefaults *myDefaults = [[NSUserDefaults alloc] initWithSuiteName:GroupId];
                            [myDefaults setObject:dirPath forKey:@"NewAudioPath"];
                            [myDefaults synchronize];
                        }
                        [self jumpPlayer];
                    }
                }];
                return;
            }

            
            if ([itemProvider hasItemConformingToTypeIdentifier:@"public.mp3"]) {
                [itemProvider loadItemForTypeIdentifier:@"public.mp3" options:nil completionHandler:^(__kindof id<NSSecureCoding>  _Nullable item, NSError * _Null_unspecified error) {
                    if ([(NSObject *)item isKindOfClass:[NSURL class]]) {
                        
                        NSData *data = [[NSData alloc] initWithContentsOfURL:(NSURL*)item];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            NSURL *sharedContainer = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:GroupId];
                            NSString *dirPath = [sharedContainer.path stringByAppendingPathComponent:@"/tmpMusic.mp3"];
                            BOOL success = [data writeToFile:dirPath atomically:YES];
                            if (success) {
                                NSUserDefaults *myDefaults = [[NSUserDefaults alloc] initWithSuiteName:GroupId];
                                [myDefaults setBool:YES forKey:@"NewMusicFlag"];
                                [myDefaults synchronize];
                            }
                            [self jumpPlayer];
                        });
                    }
                }];
            }else if ([itemProvider hasItemConformingToTypeIdentifier:@"public.file-url"]) {
                [itemProvider loadItemForTypeIdentifier:@"public.file-url" options:nil completionHandler:^(__kindof id<NSSecureCoding>  _Nullable item, NSError * _Null_unspecified error) {
                    if ([(NSObject *)item isKindOfClass:[NSURL class]]) {
                        NSURL *url = (NSURL*)item;
                        NSLog(@"%@",url.lastPathComponent);
                        if ([url.lastPathComponent hasSuffix:@"lrc"]) {
                            NSData *data = [[NSData alloc] initWithContentsOfURL:url];
                            dispatch_async(dispatch_get_main_queue(), ^{
                                NSURL *sharedContainer = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:GroupId];
                                NSString *dirPath = [sharedContainer.path stringByAppendingPathComponent:@"/tmpLrc.lrc"];
                                BOOL success = [data writeToFile:dirPath atomically:YES];
                                if (success) {
                                    NSUserDefaults *myDefaults = [[NSUserDefaults alloc] initWithSuiteName:GroupId];
                                    [myDefaults setBool:YES forKey:@"NewLrcFlag"];
                                    [myDefaults synchronize];
                                }
                                [self jumpPlayer];
                            });
                        }else if ([url.lastPathComponent hasSuffix:@"zip"]) {
                            dispatch_async(dispatch_get_main_queue(), ^{
                                NSURL *sharedContainer = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:GroupId];
                                NSString *dirPath = [sharedContainer.path stringByAppendingPathComponent:@"/tmpZip.zip"];
                                [[NSFileManager defaultManager] removeItemAtPath:dirPath error:nil];
                                NSError *error;
                                BOOL success = [[NSFileManager defaultManager] copyItemAtURL:url toURL:[NSURL fileURLWithPath:dirPath] error:&error];
                                if (success) {
                                    NSUserDefaults *myDefaults = [[NSUserDefaults alloc] initWithSuiteName:GroupId];
                                    [myDefaults setBool:YES forKey:@"NewZipFlag"];
                                    [myDefaults synchronize];
                                }
                                [self jumpPlayer];
                            });
                        }
                            
                    }
                }];
            }else if ([itemProvider hasItemConformingToTypeIdentifier:@"public.image"]) {
                
                [itemProvider loadItemForTypeIdentifier:@"public.image" options:nil completionHandler:^(__kindof id<NSSecureCoding>  _Nullable item, NSError * _Null_unspecified error) {
                    if ([(NSObject *)item isKindOfClass:[NSURL class]]) {
                        NSURL *url = (NSURL*)item;
                        NSLog(@"%@",url.lastPathComponent);
                        NSURL *sharedContainer = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:GroupId];
                        NSString *dirPath = [sharedContainer.path stringByAppendingPathComponent:[NSString stringWithFormat:@"/tmpImage.%@", url.path.pathExtension]];
                        [[NSFileManager defaultManager] removeItemAtPath:dirPath error:nil];
                        NSError *error;
                        BOOL success = [[NSFileManager defaultManager] copyItemAtURL:url toURL:[NSURL fileURLWithPath:dirPath] error:&error];
                        if (success) {
                            NSUserDefaults *myDefaults = [[NSUserDefaults alloc] initWithSuiteName:GroupId];
                            [myDefaults setObject:dirPath forKey:@"NewImagePath"];
                            [myDefaults synchronize];
                        }
                        [self jumpPlayer];
                    }
                }];
            }else if ([itemProvider hasItemConformingToTypeIdentifier:@"public.movie"] || [itemProvider hasItemConformingToTypeIdentifier:@"public.video"]) {
                
                [itemProvider loadItemForTypeIdentifier:@"public.movie" options:nil completionHandler:^(__kindof id<NSSecureCoding>  _Nullable item, NSError * _Null_unspecified error) {
                    if ([(NSObject *)item isKindOfClass:[NSURL class]]) {
                        NSURL *url = (NSURL*)item;
                        NSLog(@"%@",url.lastPathComponent);
                        NSURL *sharedContainer = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:GroupId];
                        NSString *dirPath = [sharedContainer.path stringByAppendingPathComponent:[NSString stringWithFormat:@"/tmpVideo.%@", url.path.pathExtension]];
                        [[NSFileManager defaultManager] removeItemAtPath:dirPath error:nil];
                        NSError *error;
                        BOOL success = [[NSFileManager defaultManager] copyItemAtURL:url toURL:[NSURL fileURLWithPath:dirPath] error:&error];
                        if (success) {
                            NSUserDefaults *myDefaults = [[NSUserDefaults alloc] initWithSuiteName:GroupId];
                            [myDefaults setObject:dirPath forKey:@"NewVideoPath"];
                            [myDefaults synchronize];
                        }
                        [self jumpPlayer];
                    }
                }];
            }
        }];
    }];
}

- (void)jumpPlayer {
//    [_postBtn setTitle:@"copy success" forState:UIControlStateNormal];
//    UIResponder *responder = self;
//    while (responder) {
//      if ([responder respondsToSelector:@selector(openURL:)]) {
//        [responder performSelector:@selector(openURL:) withObject:[NSURL URLWithString:@"HaoFile://"]];
//        break;
//      }
//      responder = [responder nextResponder];
//    }
//    [self.extensionContext completeRequestReturningItems:@[] completionHandler:nil];
    
    [self jump:self];
}


- (void)jumpActt {
    NSURL *url = [NSURL URLWithString:@"HaoFile://"];

    [self.extensionContext openURL:url completionHandler:^(BOOL success) {
        NSLog(@"openURL result = %d", success);
    }];
    [self.extensionContext completeRequestReturningItems:@[] completionHandler:nil];
}

- (void)jump:(UIViewController *)vc {
    UIResponder *responder = self;
    while (responder) {
        if ([responder isKindOfClass:[UIApplication class]]) {
            NSURL* url = [NSURL URLWithString:@"HaoFile://"];
            UIApplication *app = (UIApplication * )responder;
            [app openURL:url options:@{} completionHandler:^(BOOL success) {
                if (success) {
                    
                }
            }];
            break;
        }
        responder = [responder nextResponder];
    }
}


@end
