//
//  ImageTextBtn.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, NLHaoBtnType) {
    NLHaoBtnType1 = 0,//左图右文（居中）
    NLHaoBtnType2,//左图右文（居左）
    NLHaoBtnType3,//左文右图（居中）
    NLHaoBtnType4,//左文右图（居右）
    NLHaoBtnType5,//上图下文
    NLHaoBtnType6,//上图下文(图文间距10)
    NLHaoBtnType7,//左文右图（居左）
    NLHaoBtnType8,//左图右文（居右）
    NLHaoBtnType9,//左文右图（两边对齐）
};

@interface ImageTextBtn : UIButton

@property (nonatomic, assign) NLHaoBtnType type;
@property (nonatomic, copy) NSString *title;

- (id)initWithFrame:(CGRect)frame title:(NSString *)title  color:(UIColor *)color  font:(CGFloat)font icon:(NSString *)icon;

@end

NS_ASSUME_NONNULL_END
