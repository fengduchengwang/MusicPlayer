#import "LrcLine.h"

@implementation LrcLine

+ (NSMutableArray *)lrcLinesWithFileName:(NSString *)fileName {
    if (!fileName.length || ![fileName isEqualToString:fileName.lastPathComponent]) return [NSMutableArray array];
    NSString *path = [App.lrcPath stringByAppendingPathComponent:fileName];
    NSString *text = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil];
    if (!text) text = [NSString stringWithContentsOfFile:path usedEncoding:NULL error:nil];
    return [self parse:text];
}

+ (NSMutableArray<LrcLine *> *)parse:(NSString *)text {
    NSMutableArray<LrcLine *> *lines = [NSMutableArray array];
    if (!text.length) return lines;
    static NSRegularExpression *stamp;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        stamp = [NSRegularExpression regularExpressionWithPattern:@"\\[([0-9]{1,4}):([0-5]?[0-9])(?:[.:]([0-9]{1,3}))?\\]"
                                                        options:0 error:nil];
    });
    NSMutableArray *plain = [NSMutableArray array];
    __block double offset = 0;
    [text enumerateLinesUsingBlock:^(NSString *row, BOOL *stop) {
        NSString *line = [row stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        if (!line.length) return;
        if ([line.lowercaseString hasPrefix:@"[offset:"]) {
            offset = [line substringFromIndex:8].integerValue / 1000.0;
            return;
        }
        NSArray *matches = [stamp matchesInString:line options:0 range:NSMakeRange(0, line.length)];
        if (!matches.count) {
            if (![line hasPrefix:@"["]) [plain addObject:line];
            return;
        }
        NSString *word = [stamp stringByReplacingMatchesInString:line options:0 range:NSMakeRange(0, line.length) withTemplate:@""];
        for (NSTextCheckingResult *match in matches) {
            LrcLine *entry = [LrcLine new];
            NSRange fraction = [match rangeAtIndex:3];
            double part = fraction.location == NSNotFound ? 0 :
                [line substringWithRange:fraction].integerValue / pow(10, fraction.length);
            entry.seconds = 60 * [line substringWithRange:[match rangeAtIndex:1]].integerValue +
                            [line substringWithRange:[match rangeAtIndex:2]].integerValue + part;
            entry.word = word;
            [lines addObject:entry];
        }
    }];
    if (!lines.count) {
        for (NSString *word in plain) {
            LrcLine *entry = [LrcLine new];
            entry.seconds = -1;
            entry.word = word;
            [lines addObject:entry];
        }
        return lines;
    }
    for (LrcLine *entry in lines) entry.seconds = MAX(0, entry.seconds - offset);
    [lines sortWithOptions:NSSortStable usingComparator:^NSComparisonResult(LrcLine *a, LrcLine *b) {
        return [@(a.seconds) compare:@(b.seconds)];
    }];
    return lines;
}

+ (NSInteger)indexAtTime:(NSTimeInterval)time lines:(NSArray<LrcLine *> *)lines {
    if (!lines.count || lines.firstObject.seconds < 0 || !isfinite(time)) return NSNotFound;
    NSUInteger low = 0, high = lines.count;
    while (low < high) {
        NSUInteger mid = low + (high - low) / 2;
        if (lines[mid].seconds <= time) low = mid + 1;
        else high = mid;
    }
    return low ? (NSInteger)low - 1 : NSNotFound;
}

@end
