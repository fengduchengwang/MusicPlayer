//
//  UserModel.h
//  Ours
//
//  Created by hao on 2023/1/6.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface UserModel : NSObject
//登录状态
@property (nonatomic, assign) BOOL isLogin;

//用户名
@property (nonatomic, copy) NSString *userName;

//用户昵称
@property (nonatomic, copy) NSString *nickname;

//手机号
@property (nonatomic, copy) NSString *phone;

//用户ID
@property (nonatomic ,assign) NSInteger userId;

//是否设置了密码
@property (nonatomic, assign) BOOL existPassword;

//用户状态
@property (nonatomic ,assign) NSInteger userState;

//是否vip
@property (nonatomic, assign) BOOL vip;

//生日
@property (nonatomic, copy) NSString *dateOfBirth;

//邮箱
@property (nonatomic, copy) NSString *email;

//性别
@property (nonatomic, copy) NSString *sex;

//头像
@property (nonatomic, copy) NSString *headUrl;

//会员积分
@property (nonatomic ,copy) NSString *point;

//会员信息
@property (nonatomic, copy) NSDictionary *memberDic;

//是否展示会员权益
@property (nonatomic, assign) BOOL isShowPower;

//是否是老会员（21年3月29版本之前的会员）
@property (nonatomic, assign) BOOL isOldMember;

//是否是新人
@property (nonatomic, assign) BOOL isOldPeople;

- (void)loginUserData:(NSDictionary *)dic;

- (void)resetUserInfo:(NSDictionary *)dic;

- (void)clearUserInfo;

@end

NS_ASSUME_NONNULL_END
