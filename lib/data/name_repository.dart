/// The place where the app keeps the user's name.
///
/// This class is abstract, as `EntryRepository` is: it says what every place
/// for the name can do, and not how. The app passes a repository that saves
/// the name on the phone. The tests pass one that keeps it in memory.
abstract class NameRepository {
  /// Returns the name that is kept, or null when no name was ever saved.
  String? load();

  /// Keeps [name], in place of the name that was kept before.
  void save(String name);
}

/// A repository that keeps the name in memory.
///
/// It forgets the name when the app closes. Until step 5 the app kept the
/// name this way, in a field of `AppFlow`'s State. The tests still use this
/// class, because a test needs nothing to be saved.
class InMemoryNameRepository implements NameRepository {
  /// Starts with [_name], or with no name when none is given.
  InMemoryNameRepository([this._name]);

  // What this repository keeps.
  String? _name;

  @override
  String? load() => _name;

  @override
  void save(String name) {
    _name = name;
  }
}
