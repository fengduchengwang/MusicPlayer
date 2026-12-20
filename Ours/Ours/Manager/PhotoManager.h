//
//  PhotoManager.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, PhotoSelectType) {
    PhotoSelectTypeCamera = 0,
    PhotoSelectTypePhotoLibrary,
    PhotoSelectTypeAll,
};

#define Photo    [PhotoManager sharedPhotoManager]

@interface PhotoManager : NSObject

SINGLETON_H(PhotoManager)

- (void)selectPhoto:(PhotoSelectType)type finish:(ReturnObjectBlock)block;
- (void)savePhotoWithUrl:(NSString *)url;

@end

NS_ASSUME_NONNULL_END
