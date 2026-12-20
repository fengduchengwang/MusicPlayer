//
//  MusicModel.m
//  ZYMusicPlayer
//
//  Created by 王志盼 on 15/10/12.
//  Copyright © 2015年 王志盼. All rights reserved.
//

#import "MusicModel.h"

@implementation MusicModel

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        self.filename = [coder decodeObjectForKey:@"filename"];
        self.name = [coder decodeObjectForKey:@"name"];
        self.singer = [coder decodeObjectForKey:@"singer"];
        self.lrcname = [coder decodeObjectForKey:@"lrcname"];
        self.idStr = [coder decodeObjectForKey:@"idStr"];
        self.time = [coder decodeObjectForKey:@"time"];
        self.singerIcon = [coder decodeObjectForKey:@"singerIcon"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.filename forKey:@"filename"];
    [coder encodeObject:self.name forKey:@"name"];
    [coder encodeObject:self.singer forKey:@"singer"];
    [coder encodeObject:self.lrcname forKey:@"lrcname"];
    [coder encodeObject:self.idStr forKey:@"idStr"];
    [coder encodeObject:self.time forKey:@"time"];
    [coder encodeObject:self.singerIcon forKey:@"singerIcon"];
}

@end
