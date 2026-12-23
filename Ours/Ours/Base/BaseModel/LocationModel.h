//
//  LocationModel.h
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface LocationModel : NSObject
@property (nonatomic, assign) CGFloat latitude;//经纬度
@property (nonatomic, assign) CGFloat longitude;//经纬度
@property (nonatomic, copy) NSString *citycode, *adcode, *telCode;//城市码，adcode,电话区号
@property (nonatomic, copy) NSString *alphabet;//城市拼音
@property (nonatomic, copy) NSString *country, *province, *city, *district, *street, *number, *POIName, *AOIName;//详细地址
@end

NS_ASSUME_NONNULL_END
