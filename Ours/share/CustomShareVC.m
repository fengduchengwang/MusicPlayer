//
//  CustomShareVC.m
//  share
//
//  Created by hao on 2023/4/8.
//

#import "CustomShareVC.h"

#define GroupId @"group.test.player.1"

@interface CustomShareVC ()
@property (nonatomic, strong) UIButton *importButton;
@property (nonatomic, strong) UILabel *status;
@property (nonatomic, strong) UIButton *cancelButton;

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
    self.cancelButton = cancelBtn;
    cancelBtn.titleLabel.font = [UIFont systemFontOfSize:18];
    cancelBtn.backgroundColor = UIColor.whiteColor;
    [cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    [cancelBtn setTitleColor:[UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1] forState:UIControlStateNormal];
    cancelBtn.frame = CGRectMake(10, 10, 50, 30);
    [cancelBtn addTarget:self action:@selector(cancelBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:cancelBtn];
    
    UIButton *postBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.importButton = postBtn;
    postBtn.titleLabel.font = [UIFont systemFontOfSize:18];
    postBtn.backgroundColor = UIColor.whiteColor;
    [postBtn setTitle:@"导入到 Player" forState:UIControlStateNormal];
    [postBtn setTitleColor:[UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1] forState:UIControlStateNormal];
    postBtn.frame = CGRectMake(100, self.view.frame.size.height/2, self.view.frame.size.width - 200, 50);
    [postBtn addTarget:self action:@selector(didSelectPost) forControlEvents:UIControlEventTouchUpInside];
    postBtn.layer.cornerRadius = 25;
    postBtn.layer.borderColor = [UIColor colorWithRed:0 green:153/255.0 blue:255/255.0  alpha:1].CGColor;
    postBtn.layer.borderWidth = 1;
    [self.view addSubview:postBtn];
    self.status = [UILabel new];
    self.status.text = @"支持单个 MP3、LRC 或 ZIP 文件";
    self.status.textAlignment = NSTextAlignmentCenter;
    self.status.font = [UIFont systemFontOfSize:15];
    self.status.textColor = UIColor.darkGrayColor;
    self.status.numberOfLines = 0;
    [self.view addSubview:self.status];
    for (UIView *view in @[postBtn, cancelBtn, self.status]) view.translatesAutoresizingMaskIntoConstraints = NO;
    UILayoutGuide *area = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [cancelBtn.leadingAnchor constraintEqualToAnchor:area.leadingAnchor constant:16],
        [cancelBtn.topAnchor constraintEqualToAnchor:area.topAnchor constant:8],
        [cancelBtn.heightAnchor constraintEqualToConstant:44],
        [postBtn.centerXAnchor constraintEqualToAnchor:area.centerXAnchor],
        [postBtn.centerYAnchor constraintEqualToAnchor:area.centerYAnchor],
        [postBtn.widthAnchor constraintEqualToConstant:210],
        [postBtn.heightAnchor constraintEqualToConstant:50],
        [self.status.topAnchor constraintEqualToAnchor:postBtn.bottomAnchor constant:14],
        [self.status.leadingAnchor constraintEqualToAnchor:area.leadingAnchor constant:16],
        [self.status.trailingAnchor constraintEqualToAnchor:area.trailingAnchor constant:-16]
    ]];
}

- (void)showError:(NSString *)text {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.status.text = text;
        self.importButton.enabled = YES;
        self.cancelButton.enabled = YES;
    });
}

- (void)didSelectPost {
    NSExtensionItem *item = self.extensionContext.inputItems.firstObject;
    NSItemProvider *provider = item.attachments.firstObject;
    if (self.extensionContext.inputItems.count != 1 || item.attachments.count != 1) {
        [self showError:@"请一次分享一个文件"];
        return;
    }
    self.importButton.enabled = NO;
    self.cancelButton.enabled = NO;
    self.status.text = @"正在准备文件…";
    if ([provider hasItemConformingToTypeIdentifier:@"public.file-url"]) {
        [provider loadItemForTypeIdentifier:@"public.file-url" options:nil completionHandler:^(id value, NSError *error) {
            NSURL *url = [value isKindOfClass:NSURL.class] ? value : nil;
            [self stageURL:url name:url.lastPathComponent];
        }];
    } else {
        NSString *type = [provider hasItemConformingToTypeIdentifier:@"public.mp3"] ? @"public.mp3" : @"public.zip-archive";
        [provider loadFileRepresentationForTypeIdentifier:type completionHandler:^(NSURL *url, NSError *error) {
            [self stageURL:url name:provider.suggestedName ?: url.lastPathComponent];
        }];
    }
}

- (void)stageURL:(NSURL *)url name:(NSString *)name {
    if (!url.isFileURL) { [self showError:@"无法读取文件，请先保存到本机"]; return; }
    NSDictionary *flags = @{@"mp3":@"NewMusicFlag", @"lrc":@"NewLrcFlag", @"zip":@"NewZipFlag"};
    NSString *ext = url.pathExtension.lowercaseString;
    NSString *flag = flags[ext];
    if (!flag) { [self showError:@"仅支持 MP3、LRC 和 ZIP 文件"]; return; }
    NSFileManager *files = NSFileManager.defaultManager;
    NSURL *folder = [files containerURLForSecurityApplicationGroupIdentifier:GroupId];
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:GroupId];
    if (!folder || !defaults) { [self showError:@"无法访问共享目录"]; return; }
    for (NSString *pending in flags.allValues) {
        if ([defaults boolForKey:pending]) { [self showError:@"请先打开 Player 处理上一次分享"]; return; }
    }
    NSString *filename = [NSUUID.UUID.UUIDString stringByAppendingPathExtension:ext];
    NSURL *destination = [folder URLByAppendingPathComponent:filename];
    BOOL accessed = [url startAccessingSecurityScopedResource];
    NSNumber *regular;
    [url getResourceValue:&regular forKey:NSURLIsRegularFileKey error:nil];
    BOOL ok = regular.boolValue && [files copyItemAtURL:url toURL:destination error:nil];
    if (accessed) [url stopAccessingSecurityScopedResource];
    if (!ok) { [self showError:@"复制失败，请检查文件和剩余空间"]; return; }
    [defaults setObject:filename forKey:@"SharedFile"];
    [defaults setObject:name.stringByDeletingPathExtension forKey:@"SharedTrackName"];
    [defaults setBool:YES forKey:flag];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.extensionContext openURL:[NSURL URLWithString:@"HaoPlayer://"] completionHandler:^(BOOL opened) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (opened) {
                    [self finish];
                    return;
                }
                self.status.text = @"文件已就绪，请打开 Player 继续导入";
                [self.importButton removeTarget:self action:@selector(didSelectPost) forControlEvents:UIControlEventTouchUpInside];
                [self.importButton addTarget:self action:@selector(finish) forControlEvents:UIControlEventTouchUpInside];
                [self.importButton setTitle:@"完成" forState:UIControlStateNormal];
                self.importButton.enabled = YES;
                self.cancelButton.hidden = YES;
            });
        }];
    });
}

- (void)finish {
    [self.extensionContext completeRequestReturningItems:@[] completionHandler:nil];
}

@end
