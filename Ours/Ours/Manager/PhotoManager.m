//
//  PhotoManager.m
//  Ours
//
//  Created by hao on 2023/1/3.
//  Copyright © 2023 com.ours.mall. All rights reserved.
//

#import "PhotoManager.h"

@interface PhotoManager () <UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@property (nonatomic, assign) PhotoSelectType type;
@property (nonatomic, copy) ReturnObjectBlock finishBlock;
@property (nonatomic, strong) UIImagePickerController *imagePicker;
@property (nonatomic, strong) UIImageView *tmpImageView;
@end

@implementation PhotoManager

SINGLETON_M(PhotoManager)

- (void)selectPhoto:(PhotoSelectType)type finish:(ReturnObjectBlock)block {
    self.type = type;
    self.finishBlock = block;
    
    self.imagePicker = [[UIImagePickerController alloc] init];
    self.imagePicker.delegate = self;
    self.imagePicker.allowsEditing = YES;
    
    [self showAlert];
}

- (void)showAlert {
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    if (self.type == PhotoSelectTypeCamera || self.type == PhotoSelectTypeAll) {
        UIAlertAction *cameraAction = [UIAlertAction actionWithTitle:@"拍照" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]){
                self.imagePicker.sourceType = UIImagePickerControllerSourceTypeCamera;
                [VC presentViewController:self.imagePicker animated:YES completion:nil];
            }
        }];
        [actionSheet addAction:cameraAction];
    }
    if (self.type == PhotoSelectTypePhotoLibrary || self.type == PhotoSelectTypeAll) {
         UIAlertAction *photoAction = [UIAlertAction actionWithTitle:@"从相册内选择" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
               
               if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary]){
                   self.imagePicker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
                   [VC presentViewController:self.imagePicker animated:YES completion:nil];
               }
           }];
        [actionSheet addAction:photoAction];
    }
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        self.imagePicker = nil;
        self.finishBlock = nil;
    }];
    [actionSheet addAction:cancelAction];
    [VC presentViewController:actionSheet animated:YES completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<NSString *,id> *)info {
    [picker dismissViewControllerAnimated:YES completion:nil];
    UIImage *image = info[UIImagePickerControllerEditedImage] ?: info[UIImagePickerControllerOriginalImage];
    if (self.finishBlock) {
        self.finishBlock(image);
    }
    self.imagePicker = nil;
    self.finishBlock = nil;
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
    self.imagePicker = nil;
    self.finishBlock = nil;
}

- (void)savePhotoWithUrl:(NSString *)url {
    if (url.length == 0) {
        return;
    }
    _tmpImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, ScreenWidth)];
    [_tmpImageView sd_setImageWithURL:URLEncode(url) completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
        if (!image) { [Tools showToast:@"图片加载失败"]; return; }
        UIImageWriteToSavedPhotosAlbum(image, self, @selector(image:didFinishSavingWithError:contextInfo:), nil);
    }];
}

- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    if (error) {
        [Tools showToast:@"保存失败！请检查网络或者开通相册访问权限"];
    }else {
        [Tools showToast:@"保存成功！"];
    }
}

@end
