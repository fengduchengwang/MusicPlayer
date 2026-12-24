//
//  MusicModel.m
//  ZYMusicPlayer
//
//  Created by 王志盼 on 15/10/12.
//  Copyright © 2015年 王志盼. All rights reserved.
//

#import "MusicModel.h"

@implementation MusicModel

+ (BOOL)supportsSecureCoding { return YES; }

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        self.filename = [coder decodeObjectOfClass:NSString.class forKey:@"filename"];
        self.name = [coder decodeObjectOfClass:NSString.class forKey:@"name"];
        self.singer = [coder decodeObjectOfClass:NSString.class forKey:@"singer"];
        self.lrcname = [coder decodeObjectOfClass:NSString.class forKey:@"lrcname"];
        self.idStr = [coder decodeObjectOfClass:NSString.class forKey:@"idStr"];
        self.time = [coder decodeObjectOfClass:NSString.class forKey:@"time"];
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
}

- (id)copyWithZone:(NSZone *)zone {
    MusicModel *copy = [[MusicModel allocWithZone:zone] init];
    copy.idStr = self.idStr;
    copy.name = self.name;
    copy.singer = self.singer;
    copy.filename = self.filename;
    copy.lrcname = self.lrcname;
    copy.time = self.time;
    return copy;
}

@end
