/// How the writer felt that day. An enum with data (week 2): each value
/// carries the label the app shows.
enum Mood {
  happy('Happy'),
  okay('Okay'),
  sad('Sad');

  const Mood(this.label);

  final String label;
}

/// One diary entry. Its fields are final: an entry doesn't change after it
/// is made. To edit an entry, the app makes a new one with the same id and
/// puts it in the old one's place.
///
/// Step 6 saves entries on the phone as JSON text. In JSON, one entry looks
/// like this:
///
/// ```json
/// {
///   "id": 3,
///   "title": "Rain in Lahore",
///   "body": "It rained all evening.",
///   "date": "2026-11-20T00:00:00.000",
///   "mood": "happy"
/// }
/// ```
///
/// JSON has numbers and texts, and no type for a date or for a Mood. So the
/// date is saved as a text, and the mood as its name.
class Entry {
  const Entry({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    required this.mood,
  });

  /// Makes an Entry from a map, as `jsonDecode` gives it.
  ///
  /// A `factory` constructor runs code first, and then returns an object
  /// (week 6: `Weather.fromJson`). When a field is missing from [json], or
  /// has the wrong type, a cast below throws an error.
  factory Entry.fromJson(Map<String, dynamic> json) {
    // TODO 2: Read the five values out of the map, and return an Entry made
    // from them. Tell Dart the type of each value with `as`:
    //   - `json['id'] as int`, and `title` and `body` each `as String`.
    //   - The date is a text in the map. Read it `as String`, and give it
    //     to `DateTime.parse(...)`, which makes a DateTime from such a text.
    //   - The mood is a name in the map, such as `happy`. Read it
    //     `as String`, and give it to `Mood.values.byName(...)`, which finds
    //     the Mood with that name.
    // Replace the `return` line below.
    return Entry(
      id: 0,
      title: '',
      body: '',
      date: DateTime(2026),
      mood: Mood.okay,
    );
  }

  /// A number that no other entry has. Two entries can have the same title,
  /// and a title can change, so the app finds an entry by its id. The
  /// notifier gives every new entry the next free number. The id is saved
  /// with the entry, so an entry keeps its id after a restart.
  final int id;

  final String title;
  final String body;
  final DateTime date;
  final Mood mood;

  /// This entry as a map that `jsonEncode` can turn into text.
  Map<String, dynamic> toJson() {
    // TODO 3: Return a map with five keys, the same five that `fromJson`
    // reads: 'id', 'title', 'body', 'date' and 'mood'. The id, the title
    // and the body go in as they are. The date goes in as a text:
    // `date.toIso8601String()`. The mood goes in as its name: `mood.name`.
    // Replace the `return` line below.
    return {};
  }
}
