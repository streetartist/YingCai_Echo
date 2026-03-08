// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mock_data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$mockUserHash() => r'4b312a1cc84a14daaf24d26f1e341a4aef4e8f1d';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [mockUser].
@ProviderFor(mockUser)
const mockUserProvider = MockUserFamily();

/// See also [mockUser].
class MockUserFamily extends Family<User> {
  /// See also [mockUser].
  const MockUserFamily();

  /// See also [mockUser].
  MockUserProvider call(
    int id,
  ) {
    return MockUserProvider(
      id,
    );
  }

  @override
  MockUserProvider getProviderOverride(
    covariant MockUserProvider provider,
  ) {
    return call(
      provider.id,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'mockUserProvider';
}

/// See also [mockUser].
class MockUserProvider extends AutoDisposeProvider<User> {
  /// See also [mockUser].
  MockUserProvider(
    int id,
  ) : this._internal(
          (ref) => mockUser(
            ref as MockUserRef,
            id,
          ),
          from: mockUserProvider,
          name: r'mockUserProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$mockUserHash,
          dependencies: MockUserFamily._dependencies,
          allTransitiveDependencies: MockUserFamily._allTransitiveDependencies,
          id: id,
        );

  MockUserProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final int id;

  @override
  Override overrideWith(
    User Function(MockUserRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MockUserProvider._internal(
        (ref) => create(ref as MockUserRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<User> createElement() {
    return _MockUserProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MockUserProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MockUserRef on AutoDisposeProviderRef<User> {
  /// The parameter `id` of this provider.
  int get id;
}

class _MockUserProviderElement extends AutoDisposeProviderElement<User>
    with MockUserRef {
  _MockUserProviderElement(super.provider);

  @override
  int get id => (origin as MockUserProvider).id;
}

String _$mockAnnouncementsHash() => r'184fdff99c52fc28d60fb4479f146d21fb864e50';

/// See also [mockAnnouncements].
@ProviderFor(mockAnnouncements)
final mockAnnouncementsProvider =
    AutoDisposeProvider<List<Announcement>>.internal(
  mockAnnouncements,
  name: r'mockAnnouncementsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mockAnnouncementsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MockAnnouncementsRef = AutoDisposeProviderRef<List<Announcement>>;
String _$mockRecommendationsHash() =>
    r'eb5faaff03feb16632bca88db3fbe8041688a338';

/// See also [mockRecommendations].
@ProviderFor(mockRecommendations)
final mockRecommendationsProvider =
    AutoDisposeProvider<List<DailyRecommendation>>.internal(
  mockRecommendations,
  name: r'mockRecommendationsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mockRecommendationsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MockRecommendationsRef
    = AutoDisposeProviderRef<List<DailyRecommendation>>;
String _$mockActivitiesHash() => r'e21a3f5a13277dce87ae9fe0de17fb0f70bbcae6';

/// See also [mockActivities].
@ProviderFor(mockActivities)
final mockActivitiesProvider = AutoDisposeProvider<List<Activity>>.internal(
  mockActivities,
  name: r'mockActivitiesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mockActivitiesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MockActivitiesRef = AutoDisposeProviderRef<List<Activity>>;
String _$mockDiariesHash() => r'659ea5008aaa46c37c40340e64f3708a24eb99eb';

/// See also [mockDiaries].
@ProviderFor(mockDiaries)
final mockDiariesProvider = AutoDisposeProvider<List<ClassDiary>>.internal(
  mockDiaries,
  name: r'mockDiariesProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$mockDiariesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MockDiariesRef = AutoDisposeProviderRef<List<ClassDiary>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
