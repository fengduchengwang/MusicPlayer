//
//  OSBaseFallLayout.h
//  Ours
//
//  Created by hao on 2023/4/6.
//

#import <Foundation/Foundation.h>
@class OSBaseFallLayout;

NS_ASSUME_NONNULL_BEGIN

@protocol OSBasefallLayoutDelegate <NSObject>
@required
//item heigh
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(OSBaseFallLayout*)collectionViewLayout heightForWidth:(CGFloat)width atIndexPath:(NSIndexPath*)indexPath;
@optional
//section header
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(OSBaseFallLayout*)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section;
//section footer
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(OSBaseFallLayout*)collectionViewLayout referenceSizeForFooterInSection:(NSInteger)section;
@end

@interface OSBaseFallLayout : UICollectionViewLayout
@property(nonatomic,assign)UIEdgeInsets sectionInset; //sectionInset
@property(nonatomic,assign)CGFloat lineSpacing;  //line space
@property(nonatomic,assign)CGFloat itemSpacing; //item space
@property(nonatomic,assign)CGFloat colCount; //column count
@property(nonatomic,weak)id<OSBasefallLayoutDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
