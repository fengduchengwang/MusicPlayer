//
//  UILabel+Addition.m
//  Ours
//
//  Created by hao on 2023/6/6.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "UILabel+Addition.h"

@implementation UILabel (Addition)

- (void)setLineSpace:(CGFloat)lineSpace withText:(NSString *)text {
    if ([Tools isBlankString:text] || !self) {
        return;
    }
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = lineSpace;
    paragraphStyle.lineBreakMode = self.lineBreakMode;
    paragraphStyle.alignment = self.textAlignment;
    
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:text];
    [attributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [text length])];
    self.attributedText = attributedString;
}

@end
