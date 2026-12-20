//
//  OSSendMessageView.h
//  Ours
//
//  Created by hao on 2023/1/13.
//

#import "OSImageBrowserModel.h"

@implementation OSImageBrowserModel

- (instancetype)initWithURL:(NSURL *)url toView:(nullable UIView *)toView {
    if (self = [self init]) {
        self.url = url;
        self.toView = toView;
    }
    return self;
}

@end
