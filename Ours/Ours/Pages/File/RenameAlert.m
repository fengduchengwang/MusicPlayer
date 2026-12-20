//
//  RenameAlert.m
//  Ours
//
//  Created by hao on 2023/5/8.
//

#import "RenameAlert.h"

@interface RenameAlert () <UITextFieldDelegate>
@property (nonatomic, strong) UIView *topView;
@property (nonatomic, copy) NSString *fileName;
@property (nonatomic, strong) UITextField *name;
@end

@implementation RenameAlert

- (id)initWithInfo:(NSString *)fileName {
    self = [super init];
    if (self) {
        self.backgroundColor = ClearColor;
        self.fileName = fileName;
        [self loadUI];
    }
    return self;
}

- (NSString *)transPath:(NSString *)path {
    NSArray *arr = [path componentsSeparatedByString:@"."];
    if (arr.count > 0) {
        return arr[0];
    }
    return path;
}


- (void)loadUI {
    self.frame = CGRectMake(0, 0, ScreenWidth, ScreenHeight);
    UIButton *bgGrayView = [UIButton buttonWithType:UIButtonTypeCustom];
    bgGrayView.frame = self.bounds;
    bgGrayView.backgroundColor = [UIColor blackColor];
    bgGrayView.alpha = 0.5;
    [bgGrayView addTarget:self action:@selector(hide) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:bgGrayView];
    
    
    _topView = [[UIView alloc] initWithFrame:CGRectMake(30, NavigationBarHeight + 50, self.width - 60, 200)];
    _topView.backgroundColor = UIColor.whiteColor;
    [self addSubview:_topView];
    
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 10, _topView.width - 40, 55)];
    title.textColor = TextBlackColor;
    title.font = FONT_BOLD(18);
    title.text = @"rename";
    title.textAlignment = NSTextAlignmentCenter;
    [_topView addSubview:title];
    
    _name = [[UITextField alloc] initWithFrame:CGRectMake(20, title.bottom, _topView.width - 40, 40)];
    _name.keyboardType = UIKeyboardTypeDefault;
    _name.inputAccessoryView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, 0)];
    _name.delegate = self;
    _name.placeholder = @"please rename the file";
    _name.font = FONT(16);
    _name.textColor = MainColor;
    _name.textAlignment = NSTextAlignmentLeft;
    _name.clearButtonMode = UITextFieldViewModeAlways;
    [_topView addSubview:_name];
    _name.text = _fileName;
    
    NSString *tmpName = [CacheManager objectForKey:_fileName];
    if (tmpName.length > 0) {
        _name.text = tmpName;
    }else {
        _name.text = _fileName;
    }
    
    UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    saveBtn.backgroundColor = MainColor;
    saveBtn.frame = CGRectMake(20, _topView.height - 20 - 44 , _topView.width - 40, 44);
    [saveBtn setTitle:@"save" forState:UIControlStateNormal];
    [saveBtn addTarget:self action:@selector(saveAction) forControlEvents:UIControlEventTouchUpInside];
    [saveBtn showRadius:10];
    [_topView addSubview:saveBtn];
    
    [_topView showRadius:20];
    self.alpha = 0;
}

- (void)saveAction {
    if (_name.text.length > 0) {
        [CacheManager saveObject:_name.text forKey:_fileName];
    }
    if (self.saveBlock) {
        self.saveBlock();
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
