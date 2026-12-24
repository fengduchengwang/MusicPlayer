//
//  MusicModel.h
//  ZYMusicPlayer
//
//  Created by 王志盼 on 15/10/12.
//  Copyright © 2015年 王志盼. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface MusicModel : NSObject <NSSecureCoding, NSCopying>
/**
 *  歌曲名字
 */
@property (copy, nonatomic) NSString *name;
/**
 *  歌曲的文件名
 */
@property (copy, nonatomic) NSString *filename;
/**
 *  歌词的文件名
 */
@property (copy, nonatomic) NSString *lrcname;
/**
 *  歌手
 */
@property (copy, nonatomic) NSString *singer;
/**
 *  歌曲id
 */
@property (nonatomic, copy) NSString *idStr;

/**
 *  歌曲添加时间
 */
@property (nonatomic, copy) NSString *time;

@end
