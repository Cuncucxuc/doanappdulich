# 📁 GIẢI THÍCH CẤU TRÚC DỰ ÁN
## App Hướng Dẫn Du Lịch Lịch Sử Thái Nguyên

---

## 📂 lib/data/
> Chứa dữ liệu mẫu tĩnh được viết trực tiếp trong code (nếu có)

---

## 📂 lib/models/
> **Tầng Model** - Định nghĩa cấu trúc dữ liệu cho toàn bộ ứng dụng

| File | Mô tả |
|------|-------|
| `chat_message.dart` | Model tin nhắn trong chatbot AI. Gồm: nội dung tin nhắn (`text`), người gửi (`isUser`), thời gian (`timestamp`). Hỗ trợ serialize JSON để lưu lịch sử chat. |
| `comment.dart` | Model bình luận bài đăng cộng đồng. Gồm: ID, nội dung (`content`), email người dùng (`userEmail`), tên, avatar, ngày tạo. |
| `destination.dart` | Model điểm đến du lịch - quan trọng nhất trong app. Gồm: tên, vị trí, mô tả, ảnh, rating, danh mục, điểm nổi bật, **thông tin lịch sử** (`historicalInfo`), năm thành lập (`yearEstablished`), nhân vật lịch sử (`historicalFigure`), và danh sách sự kiện lịch sử (`historicalEvents`). |
| `review.dart` | Model đánh giá điểm đến. Gồm: ID đánh giá, ID địa điểm, thông tin người đánh giá, số sao (`rating`), nội dung nhận xét (`comment`), ngày tạo. |
| `tour_route.dart` | Model tuyến du lịch. Gồm: tên tuyến, mô tả, danh sách điểm dừng (`stops` - List String), ngày tạo. Được admin quản lý qua Firebase collection `tours`. |
| `travel_post.dart` | Model bài đăng chia sẻ cộng đồng. Gồm: tiêu đề, nội dung, danh sách ảnh (`imageUrls`), vị trí, rating, danh mục, số lượt thích (`likesCount`), thông tin tác giả. |
| `user_model.dart` | Model tài khoản người dùng. Gồm: email, tên hiển thị (`displayName`), số điện thoại, địa chỉ, URL ảnh đại diện (`avatarUrl`). Hỗ trợ JSON serialize/deserialize. |

---

## 📂 lib/providers/
> **Tầng Provider** - Quản lý trạng thái ứng dụng theo Pattern Provider (State Management)
> Khi dữ liệu thay đổi → Provider tự động cập nhật UI liên quan

| File | Mô tả |
|------|-------|
| `auth_provider.dart` | Quản lý trạng thái xác thực. Lưu thông tin user đang đăng nhập, xử lý đăng nhập/đăng ký/đăng xuất, cập nhật avatar và thông tin cá nhân. Gọi đến `AuthService`. |
| `comment_provider.dart` | Quản lý danh sách bình luận theo từng bài đăng. Lưu bình luận theo `Map<postId, List<Comment>>`. Hỗ trợ thêm/sửa/xóa bình luận realtime. |
| `destination_provider.dart` | Quản lý danh sách địa điểm du lịch. Lắng nghe realtime từ Firebase Firestore. Khi admin thêm/sửa/xóa địa điểm → app user tự cập nhật ngay lập tức. |
| `favorite_provider.dart` | Quản lý danh sách yêu thích của người dùng. Lưu local trong Map. Khi thích bài đăng → cập nhật `likesCount` lên Firebase. |
| `review_provider.dart` | Quản lý đánh giá theo từng địa điểm. Lắng nghe realtime từ Firestore. Cung cấp tính toán: điểm trung bình, thống kê số sao. |
| `travel_post_provider.dart` | Quản lý danh sách bài đăng cộng đồng. Lắng nghe realtime từ Firebase collection `posts`. Hỗ trợ thêm/sửa/xóa bài đăng. |

---

## 📂 lib/services/
> **Tầng Service** - Xử lý logic nghiệp vụ, kết nối API và Database
> Tách biệt hoàn toàn với UI

| File | Mô tả |
|------|-------|
| `ai_service.dart` | Kết nối với **Google Gemini 2.5 Flash API**. Quản lý ChatSession với prompt hệ thống về du lịch Thái Nguyên. Xử lý gửi/nhận tin nhắn, xử lý lỗi API. maxOutputTokens: 4096. |
| `auth_service.dart` | Xử lý đăng ký/đăng nhập/đăng xuất. Mã hóa mật khẩu bằng **SHA-256**. Lưu user local (SharedPreferences) + đồng bộ Firebase Firestore. Hỗ trợ offline. |
| `chat_history_service.dart` | Lưu và đọc lịch sử chat AI từ SharedPreferences. Giới hạn 100 tin nhắn. Serialize/deserialize JSON. |
| `comment_service.dart` | CRUD bình luận trên Firebase Firestore collection phụ. Stream realtime. |
| `destination_service.dart` | CRUD địa điểm du lịch trên Firebase Firestore collection `destinations`. Stream realtime. Parse đầy đủ các field lịch sử. |
| `image_upload_service.dart` | Upload ảnh lên **Cloudinary**. Hỗ trợ chọn từ thư viện/camera. Trả về URL ảnh sau khi upload. |
| `review_service.dart` | CRUD đánh giá trên Firebase Firestore collection `reviews`. Stream realtime theo `destinationId`. |
| `tour_route_service.dart` | Đọc tuyến du lịch từ Firebase collection `tours`. Stream realtime - khi admin cập nhật tuyến → app user thấy ngay. |
| `travel_post_service.dart` | CRUD bài đăng cộng đồng trên Firebase collection `posts`. Stream realtime. |
| `tts_service.dart` | Text-to-Speech dùng **Flutter TTS**. Hỗ trợ giọng Nam/Nữ tiếng Việt. Điều chỉnh tốc độ đọc. Dùng để đọc giới thiệu địa điểm và lịch sử. |

---

## 📂 lib/screens/
> **Tầng Màn Hình** - Toàn bộ giao diện người dùng

| File | Màn hình | Mô tả |
|------|---------|-------|
| `chat_screen.dart` | 💬 Chat AI | Giao diện chatbot. Tích hợp Google Gemini AI. Hỗ trợ nhập bằng giọng nói (STT), nghe phản hồi (TTS). Lưu/tải lịch sử chat. Gợi ý câu hỏi nhanh. |
| `community_screen.dart` | 👥 Cộng đồng | Danh sách bài đăng chia sẻ. Hiển thị ảnh slideshow, số lượt thích/bình luận realtime. Đăng bài mới qua FAB. |
| `create_post_screen.dart` | ✏️ Tạo bài đăng | Form đăng bài chia sẻ trải nghiệm du lịch. Upload nhiều ảnh. Chọn danh mục, rating, điểm nổi bật. |
| `destination_detail_screen.dart` | 🏛️ Chi tiết địa điểm | Màn hình chi tiết quan trọng nhất. Ảnh slideshow, thông tin, **section Lịch sử & Di tích** với Timeline, **AI kể chuyện lịch sử** có TTS. Đánh giá & nhận xét. Chỉ đường Google Maps. |
| `destinations_screen.dart` | 📍 Điểm đến | Danh sách địa điểm với tìm kiếm, lọc theo 7 danh mục. Ảnh nền `hinhhihih.png`. |
| `edit_profile_screen.dart` | ✏️ Chỉnh sửa hồ sơ | Form cập nhật tên, email (chỉ đọc), số điện thoại, địa chỉ. Lưu local + Firebase. |
| `favorites_screen.dart` | ❤️ Yêu thích | Danh sách địa điểm và bài đăng đã yêu thích. Ảnh nền `hinhhihih.png`. |
| `forgot_password_screen.dart` | 🔑 Quên mật khẩu | Nhập email để đặt lại mật khẩu. |
| `home_screen.dart` | 🏠 Trang chủ | Màn hình chính. Ảnh nền `anh2.png`. Card AI trợ lý. Danh sách điểm đến nổi bật ưu tiên Lịch sử. FAB "Hỏi AI". |
| `login_screen.dart` | 🔐 Đăng nhập | Giao diện đăng nhập. Nền ảnh phong cảnh. Form email + mật khẩu. |
| `post_detail_screen.dart` | 📖 Chi tiết bài đăng | Xem chi tiết bài đăng cộng đồng. Slideshow ảnh (lướt trái/phải). Nút thích, bình luận. Mở Google Maps chỉ đường đến vị trí bài đăng. |
| `profile_screen.dart` | 👤 Cá nhân | Thông tin tài khoản, ảnh đại diện. Cập nhật avatar từ camera/thư viện. Nút đăng xuất. |
| `register_screen.dart` | 📝 Đăng ký | Đăng ký tài khoản mới. Nền trắng xanh với trang trí lá. Form 4 trường. Dialog xác nhận thông tin trước khi đăng ký. |
| `reset_password_screen.dart` | 🔄 Đặt lại mật khẩu | Màn hình nhập mật khẩu mới sau khi quên mật khẩu. |
| `tour_routes_screen.dart` | 🛣️ Tuyến du lịch | Danh sách tuyến du lịch lịch sử. Card có ảnh nền đẹp. Timeline lộ trình. Nút **"Bắt đầu hành trình"** → mở Google Maps với toàn bộ waypoints theo thứ tự. |

---

## 📂 lib/widgets/
> **Widgets tái sử dụng** - Các component UI dùng nhiều nơi

| File | Mô tả |
|------|-------|
| `destination_image.dart` | Widget hiển thị ảnh địa điểm. Hỗ trợ ảnh URL (network), ảnh lỗi fallback, loading indicator. |
| `comment_bottom_sheet.dart` | Bottom sheet hiển thị danh sách bình luận. Form nhập bình luận mới. Thêm/sửa/xóa bình luận. |

---

## 📄 lib/main.dart
> **Điểm khởi động ứng dụng**
- Khởi tạo Firebase
- Khai báo tất cả Providers (MultiProvider)
- Cấu hình Theme (màu xanh lá chè `#4CAF82`, font Nunito)
- Routing: Kiểm tra đăng nhập → HomeScreen hoặc LoginScreen
- Bottom Navigation Bar 6 tab: Khám phá | Check-in | Điểm đến | Chat AI | Yêu thích | Tuyến

---

## 🔗 Mối Quan Hệ Giữa Các Thành Phần

```
main.dart
    ├── MultiProvider (khởi tạo tất cả providers)
    │       ├── AuthProvider ──────► AuthService ──────► SharedPrefs + Firebase
    │       ├── DestinationProvider ► DestinationService ► Firebase (destinations)
    │       ├── TravelPostProvider ► TravelPostService ► Firebase (posts)  
    │       ├── CommentProvider ──► CommentService ──► Firebase (comments)
    │       ├── ReviewProvider ───► ReviewService ───► Firebase (reviews)
    │       └── FavoriteProvider ─► (Local state + Firebase likes)
    │
    └── MainNavigationScreen
            ├── HomeScreen ──────► DestinationProvider
            ├── CommunityScreen ► TravelPostProvider + CommentProvider
            ├── DestinationsScreen ► DestinationProvider
            ├── ChatScreen ──────► AIService + TtsService + ChatHistoryService
            ├── FavoritesScreen ► FavoriteProvider
            └── TourRoutesScreen ► TourRouteService (Firebase tours)
```

---

## 📊 Thống Kê Dự Án

| Hạng mục | Số lượng |
|---------|---------|
| Màn hình (Screens) | 15 |
| Providers | 6 |
| Services | 10 |
| Models | 7 |
| Firebase Collections | 5 |
| Packages Flutter | ~20 |
| Dòng code ước tính | ~8,000+ |

---

*File được tạo để hỗ trợ báo cáo đồ án - App Hướng Dẫn Du Lịch Lịch Sử Thái Nguyên*
