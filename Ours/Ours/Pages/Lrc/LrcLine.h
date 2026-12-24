//
//  HomeVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import <Foundation/Foundation.h>

@interface LrcLine : NSObject
@property (nonatomic, assign) NSTimeInterval seconds;
+ (NSMutableArray<LrcLine *> *)parse:(NSString *)text;
+ (NSInteger)indexAtTime:(NSTimeInterval)time lines:(NSArray<LrcLine *> *)lines;
@property (nonatomic, copy) NSString *word;
+ (NSMutableArray *)lrcLinesWithFileName:(NSString *)fileName;
@end
