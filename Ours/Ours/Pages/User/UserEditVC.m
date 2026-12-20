//
//  UserEditVC.m
//  Ours
//
//  Created by hao on 2023/4/25.
//

#import "UserEditVC.h"
#import "PhotoManager.h"
#import "FileManager.h"

@interface UserEditVC () <UITextFieldDelegate, UIScrollViewDelegate>
@property (nonatomic, strong) UIImageView *header;
@property (nonatomic, strong) UITextField *name;
@property (nonatomic, strong) UITextField *constellation;
@property (nonatomic, strong) UIButton *btn1;
@property (nonatomic, strong) UIButton *btn2;
@property (nonatomic, strong) UIButton *btn3;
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

    UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    saveBtn.backgroundColor = MainColor;
    saveBtn.frame = CGRectMake(20, consteBg.bottom + 20  , ScreenWidth - 40, 50);
    [saveBtn setTitle:@"保存" forState:UIControlStateNormal];
    [saveBtn addTarget:self action:@selector(saveAction) forControlEvents:UIControlEventTouchUpInside];
    [saveBtn showRadius:10];
    [self.contentView addSubview:saveBtn];
    
    [self addLock:saveBtn.bottom + 20];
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
    
    [FileManager copyFileToSanbox];
    
//    [CacheManager saveObject:_header.image forKey:@"UserHeaderImage"];
//    [CacheManager setString:NotNull(_name.text) forKey:@"UserName"];
//    [CacheManager setString:NotNull(_constellation.text) forKey:@"UserConstellation"];
//    [[NSNotificationCenter defaultCenter] postNotificationName:@"UserInfoUpdate" object:nil];
//    [self backBtnClick:nil];
}

- (void)addLock:(CGFloat)offsetY {
    CGFloat itemWidth = ScreenWidth/3;
    
    _btn1 = [UIButton buttonWithType:UIButtonTypeCustom];
    _btn1.frame = CGRectMake(0, offsetY, itemWidth, itemWidth);
    [_btn1 addTarget:self action:@selector(btn1Click) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:_btn1];
    
    _btn2 = [UIButton buttonWithType:UIButtonTypeCustom];
    _btn2.frame = CGRectMake(itemWidth, offsetY, itemWidth, itemWidth);
    [_btn2 addTarget:self action:@selector(btn2Click) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:_btn2];
    
    _btn3 = [UIButton buttonWithType:UIButtonTypeCustom];
    _btn3.frame = CGRectMake(2*itemWidth, offsetY, itemWidth, itemWidth);
    [_btn3 addTarget:self action:@selector(btn3Click) forControlEvents:UIControlEventTouchUpInside];
    [_btn3 addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(jump:)]];
    [self.contentView addSubview:_btn3];
}

- (void)btn1Click {
    _btn1.selected = !_btn1.selected;
}

- (void)btn2Click {
    if (_btn1.selected) {
        _btn2.selected = !_btn2.selected;
    }
}

- (void)btn3Click {
    if (_btn2.selected) {
        _btn3.selected = !_btn3.selected;
    }
}

- (void)jump:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        if (_btn1.selected && _btn2.selected && _btn3.selected) {
            [VC showViewControllerWithName:@"FileVC"];
        }
    }
}

@end
