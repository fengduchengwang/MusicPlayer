//
//  CustomShareVC.m
//  share
//
//  Created by hao on 2023/4/8.
//

#import "CustomShareVC.h"

#define GroupId @"group.test.player.1"

@interface CustomShareVC ()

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
    
    UIButton *postBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    postBtn.titleLabel.font = [UIFont systemFontOfSize:18];
    postBtn.backgroundColor = UIColor.whiteColor;
    [postBtn setTitle:@"打开豪哥的播放器" forState:UIControlStateNormal];
    [postBtn setTitleColor:[UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1] forState:UIControlStateNormal];
    postBtn.frame = CGRectMake(100, self.view.frame.size.height/2, self.view.frame.size.width - 200, 50);
    [postBtn addTarget:self action:@selector(didSelectPost) forControlEvents:UIControlEventTouchUpInside];
    postBtn.layer.cornerRadius = 25;
    postBtn.layer.borderColor = [UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1].CGColor;
    postBtn.layer.borderWidth = 1;
    [self.view addSubview:postBtn];
}

- (void)didSelectPost {
    [self.extensionContext.inputItems enumerateObjectsUsingBlock:^(NSExtensionItem * _Nonnull extItem, NSUInteger idx, BOOL * _Nonnull stop) {
        [extItem.attachments enumerateObjectsUsingBlock:^(NSItemProvider * _Nonnull itemProvider, NSUInteger idx, BOOL * _Nonnull stop) {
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
            }
        }];
    }];
}

- (void)jumpPlayer {
    UIResponder *responder = self;
    while (responder) {
      if ([responder respondsToSelector:@selector(openURL:)]) {
        [responder performSelector:@selector(openURL:) withObject:[NSURL URLWithString:@"HaoPlayer://"]];
        break;
      }
      responder = [responder nextResponder];
    }
    [self.extensionContext completeRequestReturningItems:@[] completionHandler:nil];
}

@end
