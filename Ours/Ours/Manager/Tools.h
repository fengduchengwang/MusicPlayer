//url中文转义//
//  Tools.h
//  Hao
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef void (^ReturnNoneBlock)(void);
typedef void (^ReturnBoolBlock)(BOOL value);
typedef void (^ReturnIntBlock)(NSInteger index);
typedef void (^ReturnTwoIntBlock)(NSInteger index1, NSInteger index2);
typedef void (^ReturnDoubleBlock)(CGFloat value);
typedef void (^ReturnStrBlock)(NSString *str);
typedef void (^ReturnArrBlock)(NSArray *arr);
typedef void (^ReturnDicBlock)(NSDictionary *dic);
typedef void (^ReturnObjectBlock)(id object);
typedef void (^ReturnErrorBlock)(NSError *error);

@interface Tools : NSObject
+ (void)setEmptyMessage:(NSString *)message table:(UITableView *)table;
//根据十六进制生成颜色
+ (UIColor*) getUIColorWithHex:(int)rgbValue;
//根据颜色生成图片
+ (UIImage *)imageWithColor:(UIColor *)color;
+ (UIImage *)imageWithColor:(UIColor *)color size:(CGSize)size;
//判断对象是否为空
+ (BOOL)isBlankObject:(NSObject *)object;
//判断字符串是否为空
+ (BOOL)isBlankString:(NSString *)string;
//去掉首尾空格和换行
+ (NSString *)cutLeftRightBlankSpacing:(NSString *)content;
//判断手机号是否合法
+ (BOOL)isValidPhoneNo:(NSString *)phoneNo;
//判断邮箱是否合法
+ (BOOL)isValidEmail:(NSString *)email;
//手机号隐私处理(显示前三后四,中间*号)
+ (NSString*)phoneNoPrivacy:(NSString *)phoneNo;
//判断是否表情输入
+ (BOOL)stringContainsEmoji:(NSString *)string;
//获取随机数
+ (int)getRandomNumber:(int)startValue to:(int)endValue;
//计算系统字符串的size
+ (CGSize)getSizeByString:(NSString*)str fontValue:(CGFloat)fontValue maxSize:(CGSize)size;
+ (CGSize)getMediumSizeByString:(NSString*)str fontValue:(CGFloat)fontValue maxSize:(CGSize)size;
//显示消息框
+ (void)showToast:(NSString *)str;
//显示消息框（时间）
+ (void)showToast:(NSString *)str time:(NSTimeInterval)time;
//显示提示框
+ (void)showAlertTitle:(NSString *)title content:(NSString *)content btnText:(NSString *)btnText;
//string转json
+ (NSDictionary *)dictionaryWithJsonString:(NSString *)jsonString;
//json转string
+ (NSString *)jsonStringWithDictionary:(NSDictionary *)dic;
//string转arr
+ (NSArray *)arrayWithJsonString:(NSString *)jsonString;
//url中文转义
+ (NSString *)urlZhEncode:(NSString *)urlStr;
//打电话
+ (void)callWithPhoneNo:(NSString *)str;
//压缩尺寸
+ (UIImage *)scaleSizeImage:(UIImage *)image toSize:(CGSize)size;
//压缩容量
+ (UIImage *)scaleBiteImage:(UIImage *)image toKBite:(NSInteger)kbite;
//点赞动画
+ (void)addAttentionAnimation:(UIView *)view;
//震动
+ (void)shake;
//改变image颜色
+ (UIImage *)resetImageName:(NSString *)name color:(UIColor *)color;
//str转base64
+ (NSString *)base64String:(NSString *)str;
//NSNumber转NSString
+ (NSString *)stringWithNumber:(NSNumber *)number;
//显示loading框
+ (void)showHud;
//显示loading框带文字描述
+ (void)showHud:(NSString *)tipsString;
//隐藏loading框
+ (void)hideHud;
//时间字符串转时间戳
+ (NSInteger)timeWithString:(NSString *)dateStr formatter:(NSString *)formatter;
//时间戳转时间字符串
+ (NSString *)stringWithTime:(NSInteger)time formatter:(NSString *)formatter;
//设置粘贴板内容
+ (void)setPasteBoardContent:(NSString *)str;
//获取粘贴板内容
+ (NSString *)getPasteBoardContent;
//通过字符串获取二维码
+ (UIImage *)creatQRcodeWithString:(NSString *)codeString size:(CGFloat)size;
//打开系统设置页面
+ (void)jumpSystemSetting;
//全是字母
+ (BOOL)isLetters:(NSString *)string;
// 全是数字
+ (BOOL)isNumbers:(NSString *)string;
// 全是汉字
+ (BOOL)isChineseCharacter:(NSString *)string;

@end

