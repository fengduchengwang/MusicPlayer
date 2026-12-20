//
//  HomeVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import <Foundation/Foundation.h>

@interface LrcLine : NSObject
@property (nonatomic, copy) NSString *time;
@property (nonatomic, copy) NSString *word;
+ (NSMutableArray *)lrcLinesWithFileName:(NSString *)fileName;
@end
