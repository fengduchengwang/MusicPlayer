//
//  ShareViewController.m
//  share
//
//  Created by hao on 2023/3/29.
//

#import "ShareViewController.h"

#define GroupId @"group.test.player.1"

@interface ShareViewController ()

@property (nonatomic, strong) NSMutableArray *dataArr;

@end

@implementation ShareViewController

- (BOOL)isContentValid {
    // Do validation of contentText and/or NSExtensionContext attachments here
    return YES;
}

- (void)didSelectPost {
    [self.extensionContext.inputItems enumerateObjectsUsingBlock:^(NSExtensionItem * _Nonnull extItem, NSUInteger idx, BOOL * _Nonnull stop) {
        [extItem.attachments enumerateObjectsUsingBlock:^(NSItemProvider * _Nonnull itemProvider, NSUInteger idx, BOOL * _Nonnull stop) {
            [self.dataArr addObject:itemProvider];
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
                        }
                            
                    }
                }];
            }
        }];
    }];
}

- (NSArray *)configurationItems {
    return @[];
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
