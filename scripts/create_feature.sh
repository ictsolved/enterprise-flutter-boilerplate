#!/bin/bash

# Enterprise Flutter Boilerplate - Feature Creation Script
# This script creates a new feature with the complete folder structure and boilerplate code

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if feature name is provided
if [ $# -eq 0 ]; then
    print_error "Feature name is required!"
    echo "Usage: $0 <feature_name> [description]"
    echo ""
    echo "Examples:"
    echo "  $0 authentication"
    echo "  $0 user_profile 'User profile management'"
    echo "  $0 product_catalog 'Product catalog with search and filters'"
    exit 1
fi

FEATURE_NAME=$1
FEATURE_DESCRIPTION=${2:-"Feature description"}

# Convert to snake_case for file names and camelCase for class names
FEATURE_NAME_SNAKE=$(echo "$FEATURE_NAME" | sed 's/\([A-Z]\)/_\L\1/g' | sed 's/^_//' | tr '[:upper:]' '[:lower:]')
FEATURE_NAME_CAMEL=$(echo "$FEATURE_NAME_SNAKE" | sed 's/_./\U&/g' | sed 's/_//g')
FEATURE_NAME_PASCAL=$(echo "$FEATURE_NAME_CAMEL" | sed 's/^./\U&/')

print_info "Creating feature: $FEATURE_NAME_PASCAL"
print_info "Description: $FEATURE_DESCRIPTION"

# Create feature directory structure
FEATURE_DIR="lib/features/$FEATURE_NAME_SNAKE"
DATA_DIR="$FEATURE_DIR/data"
DOMAIN_DIR="$FEATURE_DIR/domain"
PRESENTATION_DIR="$FEATURE_DIR/presentation"

print_info "Creating directory structure..."
mkdir -p "$DATA_DIR"
mkdir -p "$DOMAIN_DIR"
mkdir -p "$PRESENTATION_DIR"

# Create barrel export file
BARREL_FILE="$FEATURE_DIR/${FEATURE_NAME_SNAKE}.dart"
cat > "$BARREL_FILE" << EOF
/// $FEATURE_NAME_PASCAL Feature
/// $FEATURE_DESCRIPTION
///
/// This file exports all the public APIs of the $FEATURE_NAME_SNAKE feature.

export 'data/${FEATURE_NAME_SNAKE}_repository.dart';
export 'domain/${FEATURE_NAME_SNAKE}_entity.dart';
export 'domain/${FEATURE_NAME_SNAKE}_use_cases.dart';
export 'presentation/${FEATURE_NAME_SNAKE}_screen.dart';
export 'presentation/${FEATURE_NAME_SNAKE}_provider.dart';
EOF

print_success "Created barrel export file"

# Create entity
ENTITY_FILE="$DOMAIN_DIR/${FEATURE_NAME_SNAKE}_entity.dart"
cat > "$ENTITY_FILE" << EOF
/// ${FEATURE_NAME_PASCAL} Entity
/// Represents the domain model for $FEATURE_DESCRIPTION
class ${FEATURE_NAME_PASCAL}Entity {
  final String id;
  final String name;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ${FEATURE_NAME_PASCAL}Entity({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create entity from JSON
  factory ${FEATURE_NAME_PASCAL}Entity.fromJson(Map<String, dynamic> json) {
    return ${FEATURE_NAME_PASCAL}Entity(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  /// Convert entity to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create a copy with modified fields
  ${FEATURE_NAME_PASCAL}Entity copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ${FEATURE_NAME_PASCAL}Entity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ${FEATURE_NAME_PASCAL}Entity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return '${FEATURE_NAME_PASCAL}Entity(id: \$id, name: \$name)';
  }
}
EOF

print_success "Created entity file"

# Create use cases
USE_CASES_FILE="$DOMAIN_DIR/${FEATURE_NAME_SNAKE}_use_cases.dart"
cat > "$USE_CASES_FILE" << EOF
import '../data/${FEATURE_NAME_SNAKE}_repository.dart';
import '${FEATURE_NAME_SNAKE}_entity.dart';

/// ${FEATURE_NAME_PASCAL} Use Cases
/// Contains business logic for $FEATURE_DESCRIPTION

class Get${FEATURE_NAME_PASCAL}UseCase {
  final ${FEATURE_NAME_PASCAL}Repository _repository;

  const Get${FEATURE_NAME_PASCAL}UseCase(this._repository);

  Future<${FEATURE_NAME_PASCAL}Entity?> call(String id) async {
    return _repository.getById(id);
  }
}

class Get${FEATURE_NAME_PASCAL}sUseCase {
  final ${FEATURE_NAME_PASCAL}Repository _repository;

  const Get${FEATURE_NAME_PASCAL}sUseCase(this._repository);

  Future<List<${FEATURE_NAME_PASCAL}Entity>> call() async {
    return _repository.getAll();
  }
}

class Create${FEATURE_NAME_PASCAL}UseCase {
  final ${FEATURE_NAME_PASCAL}Repository _repository;

  const Create${FEATURE_NAME_PASCAL}UseCase(this._repository);

  Future<${FEATURE_NAME_PASCAL}Entity> call({
    required String name,
    required String description,
  }) async {
    final entity = ${FEATURE_NAME_PASCAL}Entity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _repository.save(entity);
    return entity;
  }
}

class Update${FEATURE_NAME_PASCAL}UseCase {
  final ${FEATURE_NAME_PASCAL}Repository _repository;

  const Update${FEATURE_NAME_PASCAL}UseCase(this._repository);

  Future<${FEATURE_NAME_PASCAL}Entity> call(${FEATURE_NAME_PASCAL}Entity entity) async {
    final updatedEntity = entity.copyWith(updatedAt: DateTime.now());
    await _repository.save(updatedEntity);
    return updatedEntity;
  }
}

class Delete${FEATURE_NAME_PASCAL}UseCase {
  final ${FEATURE_NAME_PASCAL}Repository _repository;

  const Delete${FEATURE_NAME_PASCAL}UseCase(this._repository);

  Future<void> call(String id) async {
    await _repository.delete(id);
  }
}
EOF

print_success "Created use cases file"

# Create repository
REPOSITORY_FILE="$DATA_DIR/${FEATURE_NAME_SNAKE}_repository.dart"
cat > "$REPOSITORY_FILE" << EOF
import '../../core/network/network_manager.dart';
import '../domain/${FEATURE_NAME_SNAKE}_entity.dart';

/// ${FEATURE_NAME_PASCAL} Repository
/// Handles data operations for $FEATURE_DESCRIPTION
abstract class ${FEATURE_NAME_PASCAL}Repository {
  Future<List<${FEATURE_NAME_PASCAL}Entity>> getAll();
  Future<${FEATURE_NAME_PASCAL}Entity?> getById(String id);
  Future<void> save(${FEATURE_NAME_PASCAL}Entity entity);
  Future<void> delete(String id);
}

/// ${FEATURE_NAME_PASCAL} Repository Implementation
class ${FEATURE_NAME_PASCAL}RepositoryImpl implements ${FEATURE_NAME_PASCAL}Repository {
  final NetworkManager _networkManager;

  const ${FEATURE_NAME_PASCAL}RepositoryImpl(this._networkManager);

  @override
  Future<List<${FEATURE_NAME_PASCAL}Entity>> getAll() async {
    try {
      // TODO: Implement API call
      // final response = await _networkManager.get('/${FEATURE_NAME_SNAKE}s');
      // return (response.data as List)
      //     .map((json) => ${FEATURE_NAME_PASCAL}Entity.fromJson(json))
      //     .toList();

      // Mock data for now
      return [];
    } catch (e) {
      // TODO: Handle offline fallback
      rethrow;
    }
  }

  @override
  Future<${FEATURE_NAME_PASCAL}Entity?> getById(String id) async {
    try {
      // TODO: Implement API call
      // final response = await _networkManager.get('/${FEATURE_NAME_SNAKE}s/\$id');
      // return ${FEATURE_NAME_PASCAL}Entity.fromJson(response.data);

      // Mock data for now
      return null;
    } catch (e) {
      // TODO: Handle offline fallback
      rethrow;
    }
  }

  @override
  Future<void> save(${FEATURE_NAME_PASCAL}Entity entity) async {
    try {
      if (entity.id.isEmpty) {
        // TODO: Implement create API call
        // await _networkManager.post('/${FEATURE_NAME_SNAKE}s', data: entity.toJson());
      } else {
        // TODO: Implement update API call
        // await _networkManager.put('/${FEATURE_NAME_SNAKE}s/\${entity.id}', data: entity.toJson());
      }

      // TODO: Update local storage
    } catch (e) {
      // TODO: Handle offline queue
      rethrow;
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      // TODO: Implement delete API call
      // await _networkManager.delete('/${FEATURE_NAME_SNAKE}s/\$id');

      // TODO: Update local storage
    } catch (e) {
      // TODO: Handle offline queue
      rethrow;
    }
  }
}
EOF

print_success "Created repository file"

# Create provider
PROVIDER_FILE="$PRESENTATION_DIR/${FEATURE_NAME_SNAKE}_provider.dart"
cat > "$PROVIDER_FILE" << EOF
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/common/async_value.dart';
import '../data/${FEATURE_NAME_SNAKE}_repository.dart';
import '../domain/${FEATURE_NAME_SNAKE}_entity.dart';
import '../domain/${FEATURE_NAME_SNAKE}_use_cases.dart';

// Repository provider
final ${FEATURE_NAME_SNAKE}RepositoryProvider = Provider<${FEATURE_NAME_PASCAL}Repository>((ref) {
  // TODO: Inject network manager
  // return ${FEATURE_NAME_PASCAL}RepositoryImpl(ref.watch(networkManagerProvider));
  throw UnimplementedError('Repository not implemented yet');
});

// Use case providers
final get${FEATURE_NAME_PASCAL}UseCaseProvider = Provider<Get${FEATURE_NAME_PASCAL}UseCase>((ref) {
  return Get${FEATURE_NAME_PASCAL}UseCase(ref.watch(${FEATURE_NAME_SNAKE}RepositoryProvider));
});

final get${FEATURE_NAME_PASCAL}sUseCaseProvider = Provider<Get${FEATURE_NAME_PASCAL}sUseCase>((ref) {
  return Get${FEATURE_NAME_PASCAL}sUseCase(ref.watch(${FEATURE_NAME_SNAKE}RepositoryProvider));
});

final create${FEATURE_NAME_PASCAL}UseCaseProvider = Provider<Create${FEATURE_NAME_PASCAL}UseCase>((ref) {
  return Create${FEATURE_NAME_PASCAL}UseCase(ref.watch(${FEATURE_NAME_SNAKE}RepositoryProvider));
});

final update${FEATURE_NAME_PASCAL}UseCaseProvider = Provider<Update${FEATURE_NAME_PASCAL}UseCase>((ref) {
  return Update${FEATURE_NAME_PASCAL}UseCase(ref.watch(${FEATURE_NAME_SNAKE}RepositoryProvider));
});

final delete${FEATURE_NAME_PASCAL}UseCaseProvider = Provider<Delete${FEATURE_NAME_PASCAL}UseCase>((ref) {
  return Delete${FEATURE_NAME_PASCAL}UseCase(ref.watch(${FEATURE_NAME_SNAKE}RepositoryProvider));
});

// State providers
final ${FEATURE_NAME_SNAKE}ListProvider = StateNotifierProvider<${FEATURE_NAME_PASCAL}ListNotifier, AsyncValue<List<${FEATURE_NAME_PASCAL}Entity>>>(
  (ref) => ${FEATURE_NAME_PASCAL}ListNotifier(ref),
);

final ${FEATURE_NAME_SNAKE}DetailProvider = StateNotifierProvider.family<${FEATURE_NAME_PASCAL}DetailNotifier, AsyncValue<${FEATURE_NAME_PASCAL}Entity?>, String>(
  (ref, id) => ${FEATURE_NAME_PASCAL}DetailNotifier(ref, id),
);

/// ${FEATURE_NAME_PASCAL} List Notifier
class ${FEATURE_NAME_PASCAL}ListNotifier extends StateNotifier<AsyncValue<List<${FEATURE_NAME_PASCAL}Entity>>> {
  final Ref _ref;

  ${FEATURE_NAME_PASCAL}ListNotifier(this._ref) : super(const AsyncValue.loading()) {
    load${FEATURE_NAME_PASCAL}s();
  }

  Future<void> load${FEATURE_NAME_PASCAL}s() async {
    state = const AsyncValue.loading();
    try {
      final useCase = _ref.read(get${FEATURE_NAME_PASCAL}sUseCaseProvider);
      final ${FEATURE_NAME_SNAKE}s = await useCase();
      state = AsyncValue.data(${FEATURE_NAME_SNAKE}s);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> create${FEATURE_NAME_PASCAL}({
    required String name,
    required String description,
  }) async {
    try {
      final useCase = _ref.read(create${FEATURE_NAME_PASCAL}UseCaseProvider);
      final newEntity = await useCase(name: name, description: description);

      state = state.maybeWhen(
        data: (${FEATURE_NAME_SNAKE}s) => AsyncValue.data([...${FEATURE_NAME_SNAKE}s, newEntity]),
        orElse: () => AsyncValue.data([newEntity]),
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> delete${FEATURE_NAME_PASCAL}(String id) async {
    try {
      final useCase = _ref.read(delete${FEATURE_NAME_PASCAL}UseCaseProvider);
      await useCase(id);

      state = state.maybeWhen(
        data: (${FEATURE_NAME_SNAKE}s) => AsyncValue.data(
          ${FEATURE_NAME_SNAKE}s.where((entity) => entity.id != id).toList(),
        ),
        orElse: () => state,
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

/// ${FEATURE_NAME_PASCAL} Detail Notifier
class ${FEATURE_NAME_PASCAL}DetailNotifier extends StateNotifier<AsyncValue<${FEATURE_NAME_PASCAL}Entity?>> {
  final Ref _ref;
  final String _id;

  ${FEATURE_NAME_PASCAL}DetailNotifier(this._ref, this._id) : super(const AsyncValue.loading()) {
    load${FEATURE_NAME_PASCAL}();
  }

  Future<void> load${FEATURE_NAME_PASCAL}() async {
    state = const AsyncValue.loading();
    try {
      final useCase = _ref.read(get${FEATURE_NAME_PASCAL}UseCaseProvider);
      final entity = await useCase(_id);
      state = AsyncValue.data(entity);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> update${FEATURE_NAME_PASCAL}(${FEATURE_NAME_PASCAL}Entity entity) async {
    try {
      final useCase = _ref.read(update${FEATURE_NAME_PASCAL}UseCaseProvider);
      final updatedEntity = await useCase(entity);
      state = AsyncValue.data(updatedEntity);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
EOF

print_success "Created provider file"

# Create screen
SCREEN_FILE="$PRESENTATION_DIR/${FEATURE_NAME_SNAKE}_screen.dart"
cat > "$SCREEN_FILE" << EOF
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/widgets.dart';
import '${FEATURE_NAME_SNAKE}_provider.dart';

/// ${FEATURE_NAME_PASCAL} Screen
/// Main screen for $FEATURE_DESCRIPTION
class ${FEATURE_NAME_PASCAL}Screen extends ConsumerWidget {
  const ${FEATURE_NAME_PASCAL}Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ${FEATURE_NAME_SNAKE}List = ref.watch(${FEATURE_NAME_SNAKE}ListProvider);

    return AppScaffolds.standard(
      title: '$FEATURE_NAME_PASCAL',
      body: AppPageBody(
        child: ${FEATURE_NAME_SNAKE}List.when(
          loading: () => const AppLoadingPage(),
          error: (error, stack) => AppErrorPage(
            title: 'Failed to Load',
            message: error.toString(),
            onRetry: () => ref.invalidate(${FEATURE_NAME_SNAKE}ListProvider),
          ),
          data: (${FEATURE_NAME_SNAKE}s) => ${FEATURE_NAME_SNAKE}s.isEmpty
              ? AppEmptyPage(
                  title: 'No ${FEATURE_NAME_PASCAL}s Found',
                  message: 'Get started by creating your first ${FEATURE_NAME_SNAKE}.',
                  onAction: () => _showCreateDialog(context, ref),
                )
              : _build${FEATURE_NAME_PASCAL}List(context, ${FEATURE_NAME_SNAKE}s, ref),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _build${FEATURE_NAME_PASCAL}List(
    BuildContext context,
    List<${FEATURE_NAME_PASCAL}Entity> ${FEATURE_NAME_SNAKE}s,
    WidgetRef ref,
  ) {
    return ListView.builder(
      itemCount: ${FEATURE_NAME_SNAKE}s.length,
      itemBuilder: (context, index) {
        final entity = ${FEATURE_NAME_SNAKE}s[index];
        return AppCard(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(entity.name),
            subtitle: Text(entity.description),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _showDeleteDialog(context, ref, entity),
            ),
            onTap: () => _showEditDialog(context, ref, entity),
          ),
        );
      },
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    // TODO: Implement create dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Create dialog not implemented yet')),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, ${FEATURE_NAME_PASCAL}Entity entity) {
    // TODO: Implement edit dialog
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Edit \${entity.name} not implemented yet')),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, ${FEATURE_NAME_PASCAL}Entity entity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete ${FEATURE_NAME_PASCAL}'),
        content: Text('Are you sure you want to delete "\${entity.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(${FEATURE_NAME_SNAKE}ListProvider.notifier).delete${FEATURE_NAME_PASCAL}(entity.id);
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
EOF

print_success "Created screen file"

# Make the script executable
chmod +x scripts/create_feature.sh

print_success "Feature '$FEATURE_NAME_PASCAL' created successfully!"
echo ""
print_info "Generated files:"
echo "  📁 $FEATURE_DIR/"
echo "    📄 ${FEATURE_NAME_SNAKE}.dart (barrel export)"
echo "    📁 data/"
echo "      📄 ${FEATURE_NAME_SNAKE}_repository.dart"
echo "    📁 domain/"
echo "      📄 ${FEATURE_NAME_SNAKE}_entity.dart"
echo "      📄 ${FEATURE_NAME_SNAKE}_use_cases.dart"
echo "    📁 presentation/"
echo "      📄 ${FEATURE_NAME_SNAKE}_provider.dart"
echo "      📄 ${FEATURE_NAME_SNAKE}_screen.dart"
echo ""
print_warning "Next steps:"
echo "  1. Add feature routes to lib/core/navigation/app_router.dart"
echo "  2. Implement repository with actual API calls"
echo "  3. Complete the create/edit dialogs in the screen"
echo "  4. Add proper error handling and offline support"
echo "  5. Update localization files if needed"
echo ""
print_info "Usage example:"
echo "  Navigator.push(context, MaterialPageRoute(builder: (_) => const ${FEATURE_NAME_PASCAL}Screen()));"
echo ""
print_success "Happy coding! 🚀"
EOF

print_success "Created feature generation CLI script"

echo ""
print_info "To create a new feature, run:"
echo "  ./scripts/create_feature.sh <feature_name> [description]"
echo ""
print_info "Examples:"
echo "  ./scripts/create_feature.sh user_management 'User management system'"
echo "  ./scripts/create_feature.sh product_catalog 'Product catalog with search'"
