#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, LrcSource) {
    LrcSourceCloud,
    LrcSourceQQ,
    LrcSourceLibrary
};

@interface LrcMatch : NSObject
@property (nonatomic, copy, readonly) NSString *title;
@property (nonatomic, copy, readonly) NSString *artist;
@property (nonatomic, copy, readonly) NSString *identifier;
@property (nonatomic, readonly) LrcSource source;
@property (nonatomic, readonly) BOOL synced;
@end

@interface LrcClient : NSObject
- (instancetype)initWithSession:(NSURLSession *)session;
- (void)search:(NSString *)title source:(LrcSource)source completion:(void (^)(NSArray<LrcMatch *> *, NSError *))completion;
- (void)fetchText:(LrcMatch *)match completion:(void (^)(NSString *, NSError *))completion;
- (void)cancel;
@end
