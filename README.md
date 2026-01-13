# Enterprise Flutter Boilerplate

A comprehensive Flutter boilerplate designed for enterprise-level mobile applications. This project provides a solid foundation with scalable architecture, best practices, and production-ready features.

## 🚀 Features

### Architecture & Design
- **Feature-First Architecture**: Modular structure isolating each feature into its own module
- **Repository Pattern**: Clean data abstraction layer with network and local storage
- **Riverpod State Management**: Scalable, testable state management with StateNotifier and AsyncValue
- **Type-Safe Navigation**: GoRouter with deep linking support and protected routes

### UI & Theming
- **Complete Component Library**: 15+ themed components (AppBar, Scaffold, Button, Card, TextField, Dialog, Checkbox, Radio, Switch, Loader, Error screens, RefreshableContent, ErrorBoundary)
- **Consistent Page Layouts**: Loading, error, and empty states with unified theming
- **Light/Dark Mode Support**: Global theme switching with persistence
- **Material 3 Design**: Modern design system with consistent theming
- **Responsive Components**: Flexible components that adapt to different screen sizes
- **Dynamic Colors**: Material You support with fallbacks
- **Pull-to-Refresh**: Universal refresh wrapper for any scrollable content
- **Error Boundaries**: Automatic error handling and recovery for UI components

### Network & Connectivity
- **Global Network Manager**: Dio with interceptors for authentication and logging
- **Connectivity Management**: Automatic handling of network state changes
- **Global Loading States**: Built-in loading indicators for network requests
- **Error Handling**: Comprehensive error handling with user-friendly messages

### Data Persistence
- **Offline Storage**: ObjectBox for local data storage and synchronization
- **Secure Storage**: Encrypted storage for sensitive data (tokens, credentials)
- **Background Sync**: Automatic data synchronization when connectivity is restored
- **Configuration Management**: Environment-based settings and feature flags

### Services & Utilities
- **Type-Safe Localization**: Compile-time checked translations with IDE autocomplete
- **Secure Storage Service**: Encrypted key-value storage with biometric support
- **App Initialization**: Phased startup with pre-init and post-init providers
- **Error Handling**: Global error boundaries with production error screens
- **Configuration Management**: Environment-based settings and feature flags

### Analytics & Monitoring
- **Firebase Analytics**: User interaction tracking and app events
- **Crash Reporting**: Firebase Crashlytics for error monitoring
- **Push Notifications**: Firebase Cloud Messaging integration
- **Performance Monitoring**: Built-in performance tracking capabilities

## 📁 Project Structure

```
lib/
├── features/                 # Feature modules
│   └── posts/               # Example feature (CRUD operations)
│       ├── data/            # Data layer (repositories, models)
│       ├── domain/          # Domain layer (entities, use cases)
│       └── presentation/    # Presentation layer (screens, providers)
├── core/                    # Core/shared functionality
│   ├── common/             # Configuration, utilities
│   │   └── config.dart     # App configuration & environment
│   ├── navigation/         # GoRouter setup and routes
│   ├── network/            # Dio client, connectivity, loading
│   ├── providers/          # App initialization providers
│   ├── services/           # Firebase, localization, secure storage
│   ├── storage/            # ObjectBox setup and models
│   ├── theme/              # Material 3 themes and providers
│   └── widgets/            # Complete UI component library
│       ├── app_app_bar.dart       # AppBar variants
│       ├── app_scaffold.dart      # Scaffold layouts & page states
│       ├── app_button.dart        # Button with variants
│       ├── app_card.dart          # Card component
│       ├── app_text_field.dart    # Form input field
│       ├── app_dialog.dart        # Dialog components
│       ├── app_checkbox.dart      # Checkbox with label
│       ├── app_radio.dart         # Radio group component
│       ├── app_switch.dart        # Switch with label
│       ├── app_loader.dart        # Loading indicators
│       ├── app_fatal_error.dart   # Error screens
│       ├── error_boundary.dart    # Error boundaries for crash handling
│       └── refreshable_content.dart # Pull-to-refresh wrapper
├── shared/                  # Shared resources
│   ├── models/            # Shared data models
│   ├── providers/         # Shared Riverpod providers
│   └── constants/         # App-wide constants
├── app.dart                # Main app widget with providers
└── main.dart              # App entry point with initialization

assets/
└── locales/               # Localization files
    └── en.json           # English translations

scripts/
├── init.sh              # Project initialization script
└── create_feature.sh    # Feature generation CLI

.github/
└── workflows/           # CI/CD pipeline
    └── ci.yml          # GitHub Actions workflow
```

## 🛠 Setup Instructions

### Prerequisites
- Flutter SDK (3.10.4 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions
- Firebase project (for analytics, crash reporting, and notifications)

### Quick Start

Use the provided initialization script to set up the project:

```bash
# Make the script executable (first time only)
chmod +x scripts/init.sh

# Run the initialization script
./scripts/init.sh
```

The script will:
- ✅ Check Flutter installation
- ✅ Install dependencies
- ✅ Run code generation
- ✅ Validate Flutter setup
- ✅ Provide next steps

### Manual Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-org/enterprise-flutter-boilerplate.git
   cd enterprise-flutter-boilerplate
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Code generation**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Firebase setup**
   ```bash
   # Add Firebase configuration files
   # android/app/google-services.json
   # ios/Runner/GoogleService-Info.plist
   ```

5. **Environment configuration**
   ```bash
   # Create environment files
   cp .env.example .env
   # Edit .env with your configuration
   ```

### Android Setup
1. Add Firebase configuration file to `android/app/google-services.json`
2. Configure signing in `android/app/build.gradle`
3. Update package name in `android/app/build.gradle` and `android/app/src/main/AndroidManifest.xml`

### iOS Setup
1. Add Firebase configuration file to `ios/Runner/GoogleService-Info.plist`
2. Update bundle identifier in `ios/Runner/Info.plist`
3. Configure signing in Xcode

## 🚀 Usage

### Quick Start Commands

```bash
# Initialize project (dependencies, code generation, setup)
./scripts/init.sh

# Create a new feature with complete boilerplate
./scripts/create_feature.sh user_management 'User management system'
./scripts/create_feature.sh product_catalog 'Product catalog with search'
```

## ⚡ CLI Tools

### Feature Generation CLI

The boilerplate includes a powerful CLI tool for instant feature creation with complete boilerplate code.

#### Usage

```bash
./scripts/create_feature.sh <feature_name> [description]
```

#### Parameters

- `feature_name`: Name of the feature (snake_case recommended)
- `description`: Optional description of what the feature does

#### Examples

```bash
# Create user management feature
./scripts/create_feature.sh user_management 'User management system'

# Create product catalog
./scripts/create_feature.sh product_catalog 'Product catalog with search and filters'

# Create authentication
./scripts/create_feature.sh authentication 'User login and registration'

# Create settings
./scripts/create_feature.sh app_settings 'Application settings and preferences'
```

#### Generated Structure

Each command creates a complete feature with:

```
lib/features/{feature_name}/
├── data/{feature_name}_repository.dart          # Data layer with API calls
├── domain/
│   ├── {feature_name}_entity.dart              # Domain model
│   └── {feature_name}_use_cases.dart           # Business logic
└── presentation/
    ├── {feature_name}_provider.dart            # Riverpod state management
    └── {feature_name}_screen.dart              # UI screen with CRUD operations
```

#### Generated Code Features

- **Entity Model**: JSON serialization, copyWith, equality, toString
- **Use Cases**: CRUD operations (Get, GetAll, Create, Update, Delete)
- **Repository**: Network-first with offline fallback pattern
- **Provider**: Riverpod state management with AsyncValue
- **Screen**: Complete UI with loading/error/empty states
- **Barrel Export**: Clean imports with single export file

#### Next Steps After Generation

1. **Add Routes**: Update `lib/core/navigation/app_router.dart`
   ```dart
   GoRoute(
     path: '/{feature_name}',
     builder: (context, state) => const {FeatureName}Screen(),
   ),
   ```

2. **Implement API Calls**: Update repository with actual endpoints
3. **Customize UI**: Modify screen layout and add specific components
4. **Add Validation**: Implement form validation in use cases
5. **Update Localization**: Add feature-specific translations

#### Example Generated Feature

```bash
./scripts/create_feature.sh user_profile 'User profile management'
```

Creates:
- `UserProfileEntity` with id, name, email, avatar, etc.
- CRUD use cases for profile management
- Repository with API integration points
- Provider with state management
- Screen with profile form and display
- Ready-to-use barrel exports

### Project Initialization CLI

```bash
./scripts/init.sh
```

**What it does:**
- ✅ Checks Flutter installation and version
- ✅ Installs all dependencies (`flutter pub get`)
- ✅ Runs code generation (`flutter pub run build_runner build`)
- ✅ Validates setup with `flutter analyze`
- ✅ Provides next steps and troubleshooting

**First-time setup:**
```bash
chmod +x scripts/*.sh  # Make scripts executable
./scripts/init.sh      # Initialize project
```

### Auto-Generated Type-Safe Localization & Assets

The boilerplate includes **automatic code generation** for localization and assets, providing compile-time checked constants with IDE autocomplete.

#### ⚡ Auto-Generated Localization

**How it works:**
- JSON locale files are automatically parsed during build
- Dart constants and extension methods are generated
- No runtime JSON parsing - everything is compile-time safe

**Usage:**
```dart
import 'package:enterprise_flutter_boilerplate/core/services/services.dart';

// Using extension methods (recommended)
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Text(context.ok),        // 'OK' - compile-time checked!
        Text(context.loading),   // 'Loading...' - IDE autocomplete
        Text(context.login),     // 'Login' - no typos possible
        Text(context.welcome('MyApp')), // 'Welcome to MyApp'
      ],
    );
  }
}

// Using constants directly (advanced)
Text(AppLocalizations.authEmail);        // 'auth.email'
Text(tr(AppLocalizations.commonSave));  // 'Save'
```

**Adding New Translations:**

1. **Edit JSON file** (`assets/locales/en.json`):
   ```json
   {
     "features": {
       "myFeature": {
         "title": "My Feature",
         "subtitle": "Feature description"
       }
     }
   }
   ```

2. **Auto-regenerate** (happens automatically on build):
   ```bash
   flutter pub run build_runner build
   ```

3. **Use immediately** with full IDE support:
   ```dart
   Text(context.myFeatureTitle);     // Compile-time safe!
   Text(context.myFeatureSubtitle);  // IDE autocomplete
   ```

#### 🎨 Auto-Generated Asset Constants

**How it works:**
- Assets directory is automatically scanned during build
- Dart constants are generated for all assets
- Type-safe asset access with compile-time checking

**Usage:**
```dart
import 'package:enterprise_flutter_boilerplate/core/common/assets.g.dart';

// Generated constants for all assets
Image.asset(AppAssets.imagesLogoTxt);      // assets/images/logo.txt
```

**Asset Organization:**
- Automatically categorizes assets (images, icons, animations, fonts, locales)
- Generates constants based on file paths
- Removes file extensions and converts to snake_case

#### 🔧 Build Configuration

**build.yaml** handles automatic generation:
```yaml
builders:
  localization_builder:
    import: "package:enterprise_flutter_boilerplate/core/services/localization_builder.dart"
    builder_factories: ["LocalizationBuilder"]

  asset_generator:
    import: "package:enterprise_flutter_boilerplate/core/common/asset_generator.dart"
    builder_factories: ["AssetGenerator"]
```

#### ✅ Benefits

- ✅ **Zero Runtime Errors**: All constants are compile-time checked
- ✅ **Full IDE Support**: Autocomplete for all translations/assets
- ✅ **Type Safety**: No string literals, no typos in asset paths
- ✅ **Performance**: No JSON parsing, no string lookups at runtime
- ✅ **Maintenance**: Automatic updates when files change
- ✅ **Developer Experience**: Instant feedback on missing translations

### UI Components

The boilerplate includes a comprehensive set of themed UI components:

```dart
// App Bar variants
AppAppBars.standard(title: 'Dashboard')
AppAppBars.root(title: 'Home')
AppAppBars.transparent(title: 'Hero Screen')

// Scaffold layouts
AppScaffolds.standard(title: 'Page', body: content)
AppScaffolds.root(title: 'Main', body: content)
AppScaffold(bodyOnly: () => content)

// Page layouts
AppPageBody(child: content)  // Scrollable with safe area
AppLoadingPage(message: 'Loading...')  // Loading state
AppErrorPage(title: 'Error', message: 'Something went wrong')  // Error state
AppEmptyPage(title: 'Empty', message: 'No data found')  // Empty state

// Form components
AppButton(text: 'Submit', onPressed: () {}, variant: AppButtonVariant.filled)
AppTextField(labelText: 'Email', keyboardType: TextInputType.emailAddress)
AppRadioGroup(items: radioItems, onChanged: (value) => print(value))
AppSwitch(value: true, onChanged: (value) => print(value))
AppCheckbox(value: false, onChanged: (value) => print(value))
```

### Creating a New Feature

1. **Create feature structure**
   ```bash
   mkdir -p lib/features/my_feature/{data,domain,presentation}
   ```

2. **Add feature routes** in `lib/core/navigation/app_router.dart`
   ```dart
   GoRoute(
     path: '/my-feature',
     builder: (context, state) => const MyFeatureScreen(),
   ),
   ```

3. **Create feature barrel file**
   ```dart
   // lib/features/my_feature/my_feature.dart
   export 'data/my_feature_repository.dart';
   export 'domain/my_feature_entity.dart';
   export 'presentation/my_feature_screen.dart';
   ```

### Pull-to-Refresh for Any Content

The boilerplate includes a flexible `RefreshableContent` wrapper that adds pull-to-refresh functionality to any scrollable widget:

```dart
import 'package:enterprise_flutter_boilerplate/core/widgets/widgets.dart';

// Wrap any ListView, GridView, or SingleChildScrollView
RefreshableContent(
  onRefresh: () async => ref.read(myProvider.notifier).refresh(),
  child: ListView.builder(
    itemCount: items.length,
    itemBuilder: (context, index) => ListTile(title: Text(items[index])),
  ),
)

// Pre-configured variants for common use cases
RefreshableContents.listBuilder(
  onRefresh: () async => ref.read(postsProvider.notifier).refreshPosts(),
  itemCount: posts.length,
  itemBuilder: (context, index) => PostCard(post: posts[index]),
)

// Extension method for easy wrapping
anyScrollableWidget.withRefresh(onRefresh: refreshFunction)
```

### Error Boundaries for Crash Recovery

Comprehensive error handling with `ErrorBoundary` and `GlobalErrorBoundary`:

```dart
import 'package:enterprise_flutter_boilerplate/core/widgets/widgets.dart';

// Wrap specific UI sections for isolated error recovery
ErrorBoundary(
  child: ComplexWidget(),
  onError: (details) => debugPrint('Error caught: ${details.exception}'),
  errorBuilder: (details) => AppErrorPage(
    title: 'Section Error',
    message: 'This section failed to load. Please try again.',
    onRetry: () => setState(() {}),
  ),
)

// Provider-scoped error boundary with Riverpod integration
ProviderErrorBoundary(
  child: MyRiverpodWidget(),
  errorBuilder: (details) => AppErrorPage(
    title: 'Data Error',
    message: 'Failed to load data.',
    onRetry: () => ref.invalidate(myProvider),
  ),
)

// Global error boundary (automatically applied in app.dart)
GlobalErrorBoundary(child: MyApp())
```

### Async Error Handling Utilities

Helper classes for robust async operation error handling:

```dart
import 'package:enterprise_flutter_boilerplate/core/widgets/error_boundary.dart';

// Safe async operations with automatic error handling
final result = await AsyncErrorHandler.safeCall(
  () => networkManager.get('/api/data'),
  context: 'Loading user data',
  defaultValue: [],
);

// Handle errors with custom logic
await AsyncErrorHandler.handle(
  () => riskyOperation(),
  context: 'Risky operation',
  onError: (error, stack) => showErrorDialog(error.toString()),
);

// Extension methods for easier error handling
final data = await future.safe(context: 'Loading data');
await future.handleError(
  context: 'Processing data',
  onError: (error, stack) => logError(error),
);
```

### Using UI Components

```dart
import 'package:enterprise_flutter_boilerplate/core/widgets/widgets.dart';

// Using AppButton
AppButton(
  text: 'Submit',
  onPressed: () => print('Button pressed'),
  variant: AppButtonVariant.filled,
  size: AppButtonSize.medium,
)

// Using AppTextField
AppTextField(
  labelText: 'Email',
  keyboardType: TextInputType.emailAddress,
  validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
)

// Using AppCard
AppCard(
  child: Column(
    children: [
      Text('Card Title'),
      Text('Card content'),
    ],
  ),
)
```

### State Management with Riverpod

```dart
// Define a provider
final counterProvider = StateNotifierProvider<CounterNotifier, int>(
  (ref) => CounterNotifier(),
);

// Create a notifier
class CounterNotifier extends StateNotifier<int> {
  CounterNotifier() : super(0);

  void increment() => state++;
  void decrement() => state--;
}

// Use in widget
class CounterWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);

    return Column(
      children: [
        Text('Count: $count'),
        AppButton(
          text: 'Increment',
          onPressed: () => ref.read(counterProvider.notifier).increment(),
        ),
      ],
    );
  }
}
```

### Network Requests

```dart
// Inject network manager
final networkManager = ref.watch(networkManagerProvider);

// Make requests
final response = await networkManager.get('/api/data');
final result = await networkManager.post('/api/create', data: {'name': 'test'});

// With loading
ref.read(globalLoaderInstanceProvider).execute(
  () => networkManager.get('/api/data'),
  message: 'Loading data...',
);
```

## 🔒 Security & Configuration

### Environment Variables (.env)

The boilerplate uses **environment variables** for all sensitive configuration to ensure security and flexibility:

```env
# Copy from .env.example and customize
cp .env.example .env

# Edit your configuration
API_BASE_URL=https://your-api-domain.com
FIREBASE_PROJECT_ID=your-firebase-project-id
ENABLE_ANALYTICS=true
ENABLE_CRASH_REPORTING=true
ENABLE_OFFLINE_MODE=true
ENABLE_PUSH_NOTIFICATIONS=true
ENVIRONMENT=development
REQUIRE_BIOMETRIC_AUTH=false
ENABLE_DEV_TOOLS=false
ENABLE_MOCK_DATA=false
```

**Security Features:**
- ✅ **No hardcoded secrets** - All sensitive data is environment-configurable
- ✅ **Gitignored .env files** - Environment files are never committed
- ✅ **Firebase config excluded** - google-services.json and GoogleService-Info.plist are gitignored
- ✅ **Package name sanitized** - No placeholder company names
- ✅ **Global error handling** - Zone guards catch all uncaught errors

### Build Flavors

The project supports multiple build flavors with different configurations:

- **Development**: `flutter run --flavor development` (debug mode, full logging, mock data enabled)
- **Staging**: `flutter run --flavor staging` (production build with staging API)
- **Production**: `flutter run --flavor production` (optimized, crash reporting enabled)

### Global Error Handling

The boilerplate includes comprehensive error handling:

```dart
// Zone guards in main.dart catch ALL uncaught errors
runZonedGuarded(() async {
  // App initialization
}, (error, stackTrace) {
  // Automatically reported to Crashlytics
  // Shows user-friendly error screens
});
```

**Error Boundary Components:**
- `ErrorBoundary` - Wraps UI sections for isolated error recovery
- `GlobalErrorBoundary` - Catches app-wide errors with fallback screens
- `ProviderErrorBoundary` - Riverpod-integrated error boundaries
- `AsyncErrorHandler` - Utilities for safe async operations

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Widget Tests
```bash
flutter test --type=widget
```

### Integration Tests
```bash
flutter test integration_test/
```

### Code Coverage
```bash
flutter test --coverage
# View coverage report
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## 🚀 Deployment

### Android
```bash
# Build APK
flutter build apk --flavor production

# Build App Bundle
flutter build appbundle --flavor production
```

### iOS
```bash
# Build IPA
flutter build ios --flavor production
```

### CI/CD

The project includes GitHub Actions workflows for:
- Automated testing
- Code analysis
- Build generation
- Deployment to stores

## 📚 Best Practices

### Code Style
- Follow Dart style guidelines
- Use `flutter_lints` for code analysis
- Maximum line length: 120 characters
- Use meaningful variable and function names

### State Management
- Prefer Riverpod over setState for complex state
- Use AsyncValue for async operations
- Implement proper error handling
- Keep providers focused and reusable

### Architecture Guidelines
- Follow feature-first architecture
- Separate business logic from UI
- Use dependency injection with Riverpod
- Implement proper error boundaries

### Performance
- Use `const` constructors where possible
- Implement lazy loading for large lists
- Optimize images and assets
- Profile memory usage regularly

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Riverpod for state management
- Dio for HTTP client
- All contributors and maintainers

## 🎯 Inspiration & References

This boilerplate incorporates best practices and patterns inspired by:

- **CSIT Tutor Project**: Excellent app initialization patterns, dynamic color theming, and production-ready error handling
- **Material Design Guidelines**: For consistent and accessible UI components
- **Clean Architecture**: Domain-driven design principles
- **Firebase Documentation**: Best practices for Firebase services integration

Key patterns adopted from the CSIT Tutor project:
- **App Initialization Providers**: Pre-init and post-init phases for proper service startup
- **Dynamic Color Support**: Material You theming with fallbacks
- **Error Widget Builder**: Production-ready error screens
- **FCM Permission Handling**: User consent flows for notifications
- **Feature Organization**: Clear separation of data, domain, and presentation layers

## 📞 Support

For support, email support@yourcompany.com or create an issue in this repository.

---

**Happy coding! 🚀**
