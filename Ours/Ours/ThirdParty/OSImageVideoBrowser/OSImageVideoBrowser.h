//
//  OSSendMessageView.h
//  Ours
//
//  Created by hao on 2023/1/13.
//

#import <UIKit/UIKit.h>
#import "OSImageBrowserModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface OSImageVideoBrowser : UIViewController

@property (nonatomic, strong) NSArray <OSImageBrowserModel *> *images;
@property (nonatomic, assign) NSInteger index;

@end

NS_ASSUME_NONNULL_END
