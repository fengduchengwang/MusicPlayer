//
//  OSSendMessageView.h
//  Ours
//
//  Created by hao on 2023/1/13.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface OSImageBrowserModel : NSObject

@property (nonatomic, weak) UIView *toView;//一般填imageView，可不填
@property (nonatomic, strong) NSURL *url;//网络的资源或者本地的资源
@property (nonatomic, assign) BOOL isVideo;//是视频资源
@property (nonatomic, strong) NSString *corverImageUrl;//视频封面图路径
@property (nonatomic, strong) UIImage *image;//image优先级高于url

- (instancetype)initWithURL:(NSURL *)url toView:(nullable UIView *)toView;

@end

NS_ASSUME_NONNULL_END
