# Blocc - Flutter App with Google Sign-In

Ứng dụng Flutter với tính năng đăng nhập Google được xây dựng theo Clean Architecture.

## 🏗️ Cấu trúc dự án

```
lib/
├── core/
│   └── routers/
│       ├── router_custom.dart
│       └── router_name.dart
├── features/
│   ├── auth/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart
│   │   │   └── usecases/
│   │   │       ├── sign_in_with_google_usecase.dart
│   │   │       ├── sign_out_usecase.dart
│   │   │       └── get_current_user_usecase.dart
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   └── user_model.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository_impl.dart
│   │   │   └── datasources/
│   │   │       └── auth_local_datasource.dart
│   │   └── presentation/
│   │       ├── cubit/
│   │       │   └── auth_cubit.dart
│   │       └── pages/
│   │           └── login/
│   │               └── login_screen.dart
│   ├── home/
│   │   └── presentation/
│   │       └── pages/
│   │           └── home_screen.dart
│   └── slash/
│       └── presentation/
│           ├── cubit/
│           │   └── slash_cubit.dart
│           └── pages/
│               └── slash_screen.dart
└── main.dart
```

## 🔄 Luồng ứng dụng

1. **Slash Screen** → Hiển thị logo app trong 2 giây
2. **Login Screen** → Màn hình đăng nhập với nút Google Sign-In
3. **Home Screen** → Trang chủ với thông tin user và nút logout

## 🚀 Tính năng

### ✅ Đã hoàn thành
- [x] Clean Architecture pattern
- [x] Google Sign-In (không sử dụng Firebase)
- [x] Lưu trữ dữ liệu local với SharedPreferences
- [x] State management với BLoC/Cubit
- [x] Navigation với GoRouter
- [x] Giao diện đẹp và responsive
- [x] Xử lý lỗi và loading states

### 🎨 Giao diện
- **Slash Screen**: Logo app với loading indicator
- **Login Screen**: Giao diện đăng nhập hiện đại với nút Google
- **Home Screen**: Dashboard với thông tin user và các tính năng

## 📱 Cài đặt

1. **Clone repository**
```bash
git clone <repository-url>
cd blocc
```

2. **Cài đặt dependencies**
```bash
flutter pub get
```

3. **Chạy ứng dụng**
```bash
flutter run
```

## ⚙️ Cấu hình Google Sign-In

1. **Google Cloud Console**
   - Tạo project mới
   - Bật Google Sign-In API
   - Tạo OAuth 2.0 credentials
   - Lấy Client ID

2. **Cập nhật Client ID**
   - Thay thế Client ID trong `main.dart` và `auth_repository_impl.dart`

## 🏛️ Clean Architecture

### Domain Layer
- **Entities**: UserEntity
- **Repositories**: AuthRepository (interface)
- **Use Cases**: SignInWithGoogle, SignOut, GetCurrentUser

### Data Layer
- **Models**: UserModel
- **Repositories**: AuthRepositoryImpl
- **Data Sources**: AuthLocalDataSource

### Presentation Layer
- **Cubit**: AuthCubit
- **Screens**: LoginScreen, HomeScreen, SlashScreen

## 🔧 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  bloc: ^9.0.0
  flutter_bloc: ^9.1.1
  go_router: ^16.0.0
  google_sign_in: ^6.2.1
  shared_preferences: ^2.2.2
```

## 📝 Lưu ý

- Ứng dụng không sử dụng Firebase, chỉ dùng Google Sign-In
- Dữ liệu user được lưu locally với SharedPreferences
- Tuân thủ Clean Architecture pattern
- Sử dụng BLoC pattern cho state management
- Navigation với GoRouter

## 🎯 Tính năng tương lai

- [ ] Thêm các phương thức đăng nhập khác
- [ ] Cải thiện UI/UX
- [ ] Thêm unit tests
- [ ] Thêm integration tests
- [ ] Hỗ trợ dark mode
