//
//  ListView.m
//  Ours
//
//  Created by hao on 2023/4/25.
//

#import "ListView.h"

@interface ListView ()

@end

@implementation ListView

- (id)initWithFrame:(CGRect)frame dic:(NSDictionary *)dic {
    self = [super initWithFrame:frame];
    if (self) {
        [self loadData:dic];
    }
    return self;
}

- (void)loadData:(NSDictionary *)dic  {
    _lead = [[UIImageView alloc] initWithFrame:CGRectMake(10, 20, 20, 20)];
    _lead.image = ImageWithName(dic[@"icon"]);
    [self addSubview:_lead];
    
    _title = [[UILabel alloc] initWithFrame:CGRectMake(_lead.right + 5, 20, 200, 20)];
    _title.width = MAX(0, self.width - _title.x - 98);
    _title.textColor = TextBlackColor;
    _title.text = dic[@"title"];
    _title.font = FONT(15);
    [self addSubview:_title];
    
    _right = [[ImageTextBtn alloc] initWithFrame:CGRectMake(SafeWidth/2, 0, SafeWidth/2, 60) title:dic[@"desc"] color:TextGrayColor font:12 icon:@"ic_right_row"];
    _right.type = NLHaoBtnType4;
    _right.userInteractionEnabled = NO;
    [self addSubview:_right];
}

@end
