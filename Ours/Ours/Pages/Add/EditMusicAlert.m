//
//  EditMusicAlert.m
//  Ours
//
//  Created by hao on 2023/3/30.
//

#import "EditMusicAlert.h"

@interface EditMusicAlert () <UITextFieldDelegate>
@property (nonatomic, strong) UIView *topView;
@property (nonatomic, strong) NSMutableDictionary *info;
@property (nonatomic, strong) UITextField *name;
@property (nonatomic, strong) UITextField *singer;
@end

@implementation EditMusicAlert

- (id)initWithInfo:(NSMutableDictionary *)info {
    self = [super init];
    if (self) {
        self.backgroundColor = ClearColor;
        self.info = info;
        [self loadUI];
    }
    return self;
}

- (void)loadUI {
    self.frame = CGRectMake(0, 0, ScreenWidth, ScreenHeight);
    UIButton *bgGrayView = [UIButton buttonWithType:UIButtonTypeCustom];
    bgGrayView.frame = self.bounds;
    bgGrayView.backgroundColor = [UIColor blackColor];
    bgGrayView.alpha = 0.5;
    [bgGrayView addTarget:self action:@selector(hide) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:bgGrayView];
    
    
    _topView = [[UIView alloc] initWithFrame:CGRectMake(30, NavigationBarHeight + 50, self.width - 60, 300)];
    _topView.backgroundColor = UIColor.whiteColor;
    [self addSubview:_topView];
    
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 10, _topView.width - 40, 55)];
    title.textColor = TextBlackColor;
    title.font = FONT_BOLD(18);
    title.text = _info[@"title"];
    title.textAlignment = NSTextAlignmentCenter;
    [_topView addSubview:title];
    
    _name = [[UITextField alloc] initWithFrame:CGRectMake(20, title.bottom, _topView.width - 40, 40)];
    _name.keyboardType = UIKeyboardTypeDefault;
    _name.inputAccessoryView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0)];
    _name.delegate = self;
    _name.placeholder = @"请输入歌名";
    _name.font = FONT(16);
    _name.textColor = MainColor;
    _name.textAlignment = NSTextAlignmentLeft;
    _name.clearButtonMode = UITextFieldViewModeWhileEditing;
    [_topView addSubview:_name];
    NSString *nameStr = _info[@"name"];
    if (nameStr.length > 0) {
        _name.text = nameStr;
    }
    
    _singer = [[UITextField alloc] initWithFrame:CGRectMake(20, _name.bottom + 10, _topView.width - 40, 40)];
    _singer.keyboardType = UIKeyboardTypeDefault;
    _singer.inputAccessoryView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0)];
    _singer.delegate = self;
    _singer.placeholder = @"请输入歌手名";
    _singer.font = FONT(16);
    _singer.textColor = MainColor;
    _singer.textAlignment = NSTextAlignmentLeft;
    _singer.clearButtonMode = UITextFieldViewModeWhileEditing;
    [_topView addSubview:_singer];
    NSString *singerStr = _info[@"singer"];
    if (singerStr.length > 0) {
        _singer.text = singerStr;
    }
    
    UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    saveBtn.backgroundColor = MainColor;
    saveBtn.frame = CGRectMake(20, _topView.height - 20 - 44 , _topView.width - 40, 44);
    [saveBtn setTitle:@"保存" forState:UIControlStateNormal];
    [saveBtn addTarget:self action:@selector(saveAction) forControlEvents:UIControlEventTouchUpInside];
    [saveBtn showRadius:10];
    [_topView addSubview:saveBtn];
    
    [_topView showRadius:20];
    self.alpha = 0;
}

- (void)saveAction {
    if (![_name.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet].length) {
        [Tools showToast:@"请输入歌曲名称"];
        [_name becomeFirstResponder];
        return;
    }
    self.userInteractionEnabled = NO;
    _info[@"singer"] = _singer.text;
    _info[@"name"] = _name.text;
    if (self.saveBlock) {
        self.saveBlock([_info copy]);
    }
    [self hide];
}

- (void)show {
    [UIView animateWithDuration:0.3 animations:^{
        self.alpha = 1;
    } completion:^(BOOL finished) {
        
    }];
    [TopWindow addSubview:self];
}

- (void)hide {
    [UIView animateWithDuration:0.3 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

@end
