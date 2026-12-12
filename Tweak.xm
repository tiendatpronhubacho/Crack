#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <StoreKit/StoreKit.h>

// 1. Hook các hàm kiểm tra Boolean (Đúng/Sai)
%hook NSObject
- (BOOL)isPurchased { return YES; }
- (BOOL)isPremium { return YES; }
- (BOOL)isVip { return YES; }
- (BOOL)isPro { return YES; }
- (BOOL)isUnlocked { return YES; }
- (BOOL)validateLicense { return YES; }
- (BOOL)validateReceipt { return YES; }
- (BOOL)isSubscribed { return YES; }
- (BOOL)isActive { return YES; }
- (BOOL)isValid { return YES; }
%end

// 2. Hook màn hình nhập Key (Ép nó nhận mọi key)
%hook UIViewController
- (void)checkLicense:(id)sender {
    // Bỏ qua hàm gốc, tự động gọi hàm mở khóa
    [self performSelector:@selector(unlockPremium) withObject:nil];
}
%end

// 3. Hook bộ nhớ lưu trữ (Ép nó nhớ là đã mua)
%hook NSUserDefaults
- (BOOL)boolForKey:(id)key {
    NSString *keyStr = [key lowercaseString];
    if ([keyStr containsString:@"purchase"] || 
        [keyStr containsString:@"premium"] || 
        [keyStr containsString:@"vip"] || 
        [keyStr containsString:@"pro"] || 
        [keyStr containsString:@"license"] ||
        [keyStr containsString:@"sub"]) {
        return YES;
    }
    return %orig;
}
%end

// 4. Hook StoreKit (Chặn bảng thanh toán thật, giả lập mua thành công)
%hook SKPaymentQueue
- (void)addPayment:(SKPayment *)payment {
    // Tạo một giao dịch giả
    SKPaymentTransaction *fakeTransaction = [[SKPaymentTransaction alloc] init];
    [fakeTransaction setValue:@(SKPaymentTransactionStatePurchased) forKey:@"transactionState"];
    [fakeTransaction setValue:payment forKey:@"payment"];
    [fakeTransaction setValue:[NSUUID UUID] forKey:@"transactionIdentifier"];
    
    // Gửi thông báo mua thành công tới app
    [[SKPaymentQueue defaultQueue] performSelector:@selector(_notifyObserversForTransaction:) withObject:fakeTransaction];
    
    // Không gọi hàm gốc (để nó không hiện bảng nhập Apple ID)
}
%end
