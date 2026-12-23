//
//  HomeVC.h
//  Ours
//
//  Created by hao on 2023/1/3.
//

#import "LrcLine.h"
@implementation LrcLine
+ (NSMutableArray *)lrcLinesWithFileName:(NSString *)fileName;
{
    if (!fileName) return nil;
    NSMutableArray *lrcLines = [NSMutableArray array];
    NSURL *url = [NSURL fileURLWithPath:StrFormat(@"%@%@", App.lrcPath, fileName)];
    NSString *lrcStr = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:nil];
    //分割字符串，以换行符进行分割，将一句句歌词单独分割出来
    NSArray *lrcCmps = [lrcStr componentsSeparatedByString:@"\n"];
    
    [lrcCmps enumerateObjectsUsingBlock:^(NSString *lineStr, NSUInteger idx, BOOL * _Nonnull stop) {
        LrcLine *lrcLine = [[LrcLine alloc] init];
        [lrcLines addObject:lrcLine];
        
        // 如果是歌词的头部信息（歌名、歌手、专辑）
        if ([lineStr hasPrefix:@"[ti:"] || [lineStr hasPrefix:@"[ar:"] || [lineStr hasPrefix:@"[al:"] ) {
            NSString *word = [[lineStr componentsSeparatedByString:@":"] lastObject];
            lrcLine.word = [word substringToIndex:word.length - 1];
        } else if ([lineStr hasPrefix:@"["]) { // 非头部信息
            NSArray *array = [lineStr componentsSeparatedByString:@"]"];
            lrcLine.time = [[array firstObject] substringFromIndex:1];
            lrcLine.word = [array lastObject];
        }
    }];
    if (lrcLines.count == 0) {
        return nil;
    }else{
//        for (int i = 0; i < 6; i++) {
//            LrcLine *lrcLine = [[LrcLine alloc] init];
//            lrcLine.time = @"00:00.00";
//            lrcLine.word = @"";
//            [lrcLines insertObject:lrcLine atIndex:0];
//        }
        return lrcLines;
    }
    
}
@end
