# 🔧 Sửa Lỗi Không Hiển Thị Đánh Giá

## Vấn đề
Bạn đã viết đánh giá nhưng không thấy hiển thị trong màn hình chi tiết địa điểm.

## Nguyên nhân
Firestore Rules chưa có quy tắc cho collection `reviews`.

## Giải pháp

### Bước 1: Cập nhật Firestore Rules

1. Vào Firebase Console → **Firestore Database** → **Rules**
2. Thay thế toàn bộ rules bằng code này:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Collection: users
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create: if true;
      allow update: if request.auth != null && request.auth.token.email == userId;
      allow delete: if false;
    }
    
    // Collection: destinations
    match /destinations/{destinationId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null;
    }
    
    // Collection: reviews - THÊM MỚI
    match /reviews/{reviewId} {
      // Ai cũng có thể đọc đánh giá
      allow read: if true;
      
      // Chỉ user đã đăng nhập mới tạo đánh giá
      allow create: if request.auth != null;
      
      // Chỉ người tạo mới sửa/xóa được
      allow update, delete: if request.auth != null 
                            && request.auth.token.email == resource.data.userId;
    }
  }
}
```

3. Click **"Publish"**

### Bước 2: Kiểm tra lại

1. Chạy app: `flutter run`
2. Vào chi tiết địa điểm
3. Click **"Viết đánh giá"**
4. Nhập nội dung và gửi
5. Kiểm tra Firebase Console → Firestore → collection `reviews`
6. Refresh màn hình app → Đánh giá sẽ hiển thị

## Giải thích Rules

```javascript
match /reviews/{reviewId} {
  // Ai cũng xem được đánh giá
  allow read: if true;
  
  // Chỉ user đã đăng nhập mới viết đánh giá
  allow create: if request.auth != null;
  
  // Chỉ người viết mới sửa/xóa được
  allow update, delete: if request.auth != null 
                        && request.auth.token.email == resource.data.userId;
}
```

## Kiểm tra Console Log

Khi viết đánh giá, xem console log:
- ✅ Thành công: `Đã thêm đánh giá`
- ❌ Lỗi: `[PERMISSION_DENIED]` → Rules chưa đúng

## Kết luận

Sau khi cập nhật Firestore Rules, đánh giá sẽ được lưu và hiển thị bình thường! 🎉
