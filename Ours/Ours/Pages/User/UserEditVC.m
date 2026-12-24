//
//  UserEditVC.m
//  Ours
//
//  Created by hao on 2023/4/25.
//

#import "UserEditVC.h"
#import "PhotoManager.h"
#import "TZImagePickerController.h"

@interface UserEditVC () <UITextFieldDelegate, UIScrollViewDelegate>
@property (nonatomic, strong) UIImageView *header;
@property (nonatomic, strong) UITextField *name;
@property (nonatomic, strong) UITextField *constellation;
@end

@implementation UserEditVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"修改个人信息";
}

- (void)loadView {
    [super loadView];
    [self loadUI];
}

- (void)loadUI {
    UIImage *image = [CacheManager objectForKey:@"UserHeaderImage"];
    _header = [[UIImageView alloc] initWithFrame:CGRectMake(ScreenWidth/2 - 60, 20, 120, 120)];
    _header.userInteractionEnabled = YES;
    if (image) {
        _header.image = image;
    }else {
        _header.image = ImageWithName(@"header");
    }
    [_header addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(headerTap)]];
    [_header showRadius:_header.height/2];
    [self.contentView addSubview:_header];
    
    UIView *nameBg = [[UIView alloc] initWithFrame:CGRectMake(20, _header.bottom +20, ScreenWidth - 40, 50)];
    nameBg.backgroundColor = UIColor.whiteColor;
    [nameBg showRadius:8];
    [self.contentView addSubview:nameBg];
    
    _name = [[UITextField alloc] initWithFrame:CGRectMake(10, 0, nameBg.width - 10, nameBg.height)];
    _name.keyboardType = UIKeyboardTypeDefault;
    _name.inputAccessoryView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0)];
    _name.delegate = self;
    _name.placeholder = @"请输入你的昵称";
    _name.text = [CacheManager stringValueForKey:@"UserName"];
    _name.font = FONT(16);
    _name.textColor = MainColor;
    _name.textAlignment = NSTextAlignmentLeft;
    _name.clearButtonMode = UITextFieldViewModeAlways;
    [nameBg addSubview:_name];
    
    UIView *consteBg = [[UIView alloc] initWithFrame:CGRectMake(20, nameBg.bottom + 20, ScreenWidth - 40, 50)];
    consteBg.backgroundColor = UIColor.whiteColor;
    [consteBg showRadius:8];
    [self.contentView addSubview:consteBg];

    _constellation = [[UITextField alloc] initWithFrame:CGRectMake(10, 0, consteBg.width - 10, consteBg.height)];
    _constellation.backgroundColor = UIColor.whiteColor;
    _constellation.keyboardType = UIKeyboardTypeDefault;
    _constellation.inputAccessoryView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0)];
    _constellation.delegate = self;
    _constellation.placeholder = @"请输入你的星座";
    _constellation.text = [CacheManager stringValueForKey:@"UserConstellation"];
    _constellation.font = FONT(16);
    _constellation.textColor = MainColor;
    _constellation.textAlignment = NSTextAlignmentLeft;
    _constellation.clearButtonMode = UITextFieldViewModeAlways;
    [_constellation showRadius:8];
    [consteBg addSubview:_constellation];
    
    UIButton *lrcBg = [[UIButton alloc] initWithFrame:CGRectMake(20, consteBg.bottom + 20, ScreenWidth - 40, 50)];
    lrcBg.backgroundColor = UIColor.whiteColor;
    [lrcBg showRadius:8];
    [lrcBg addTarget:self action:@selector(lrcBgUpdate) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:lrcBg];

    UILabel *lrcBgDesc = [[UILabel alloc] initWithFrame:CGRectMake(10, 0, SafeWidth, lrcBg.height)];
    lrcBgDesc.textColor = MainColor;
    lrcBgDesc.text = @"歌词背景";
    lrcBgDesc.font = FONT(16);
    [lrcBg addSubview:lrcBgDesc];
    
    ImageTextBtn *right = [[ImageTextBtn alloc] initWithFrame:CGRectMake(lrcBg.width - 105, 0, 100, lrcBg.height) title:@" " color:TextGrayColor font:12 icon:@"ic_right_row"];
    right.type = NLHaoBtnType4;
    right.userInteractionEnabled = NO;
    [lrcBg addSubview:right];
    
    UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    saveBtn.backgroundColor = MainColor;
    saveBtn.frame = CGRectMake(20, lrcBg.bottom + 20  , ScreenWidth - 40, 50);
    [saveBtn setTitle:@"保存" forState:UIControlStateNormal];
    [saveBtn addTarget:self action:@selector(saveAction) forControlEvents:UIControlEventTouchUpInside];
    [saveBtn showRadius:10];
    [self.contentView addSubview:saveBtn];
}

- (void)lrcBgUpdate {
    TZImagePickerController *imagePicker = [[TZImagePickerController alloc] initWithMaxImagesCount:1 columnNumber:3 delegate:nil];
    imagePicker.modalPresentationStyle = UIModalPresentationPageSheet;
    imagePicker.allowPickingVideo = NO;
    imagePicker.sortAscendingByModificationDate = NO;
    [imagePicker setDidFinishPickingPhotosHandle:^(NSArray<UIImage *> *photos, NSArray *assets, BOOL isStop) {
        UIImage *image = photos.firstObject;
        if (image) {
            [CacheManager saveObject:image forKey:@"LrcBgImage"];
            [[NSNotificationCenter defaultCenter] postNotificationName:@"LrcBgUpdateNotification" object:nil];
            [Tools showToast:@"歌词背景添加成功" time:2];
        }
    }];
    [VC presentViewController:imagePicker animated:YES completion:nil];
}

- (void)headerTap {
    kWeakself;
    [Photo selectPhoto:PhotoSelectTypeAll finish:^(id object) {
        UIImage *image = (UIImage *)object;
        if (image) {
            weakSelf.header.image = image;
        }
    }];
}

- (void)saveAction {
    [CacheManager saveObject:_header.image forKey:@"UserHeaderImage"];
    [CacheManager setString:NotNull(_name.text) forKey:@"UserName"];
    [CacheManager setString:NotNull(_constellation.text) forKey:@"UserConstellation"];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"UserInfoUpdate" object:nil];
    [self backBtnClick:nil];
}

@end
