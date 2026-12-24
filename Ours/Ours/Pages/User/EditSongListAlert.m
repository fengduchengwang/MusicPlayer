//
//  EditSongListAlert.m
//  Ours
//
//  Created by hao on 2023/4/28.
//

#import "EditSongListAlert.h"

@interface EditSongListAlert () <UITextFieldDelegate>
@property (nonatomic, strong) UIView *topView;
@property (nonatomic, strong) UITextField *name;
@property (nonatomic, copy) NSString *oldName;
@end

@implementation EditSongListAlert

- (id)initWithName:(NSString *)name {
    self = [super init];
    if (self) {
        self.backgroundColor = ClearColor;
        self.oldName = name;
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
    
    
    _topView = [[UIView alloc] initWithFrame:CGRectMake(30, ScreenHeight/2 - 200, self.width - 60, 200)];
    _topView.backgroundColor = UIColor.whiteColor;
    [self addSubview:_topView];
    
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 10, _topView.width - 40, 55)];
    title.textColor = TextBlackColor;
    title.font = FONT_BOLD(18);
    title.text = self.oldName.length > 0 ? @"编辑歌单" : @"新建歌单";
    title.textAlignment = NSTextAlignmentCenter;
    [_topView addSubview:title];
    
    _name = [[UITextField alloc] initWithFrame:CGRectMake(20, title.bottom, _topView.width - 40, 40)];
    _name.keyboardType = UIKeyboardTypeDefault;
    _name.inputAccessoryView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0)];
    _name.delegate = self;
    _name.placeholder = @"请输入歌单名称";
    _name.font = FONT(16);
    _name.textColor = MainColor;
    _name.textAlignment = NSTextAlignmentLeft;
    _name.clearButtonMode = UITextFieldViewModeWhileEditing;
    [_topView addSubview:_name];
    if (self.oldName.length > 0) {
        _name.text = self.oldName;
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
    if (!_name.text.length) { [Tools showToast:@"请输入歌单名称"]; return; }
    BOOL success = NO;
    if (_oldName.length > 0) {
        success = [MusicManager renameSongList:_oldName newName:_name.text];
    }else {
        success = [MusicManager newSongList:_name.text];
    }
    if (success) {
        self.userInteractionEnabled = NO;
        if (!_oldName.length && self.created) self.created([_name.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]);
        [self hide];
    }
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
