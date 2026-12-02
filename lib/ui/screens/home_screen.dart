import 'package:material_ui/material_ui.dart';

import '../../data/entry.dart';
import '../../data/weather.dart';
import '../../logic/entries_notifier.dart';
import '../../logic/entry_queries.dart';
import '../widgets/entry_card.dart';
import '../widgets/weather_line.dart';
import 'entry_detail_screen.dart';
import 'entry_form_screen.dart';

/// Step 6 of Roznamcha: the home screen.
///
/// It greets the user, shows the current temperature, and shows the diary's
/// entries in a list that the user can search and sort. A tap on an entry
/// opens its detail screen, and the + button opens the form screen.
///
/// It is a StatefulWidget, because it has things to remember that belong to
/// this screen alone: the search text and the chosen order. The entries
/// belong to the whole app, so they live in the notifier.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.name,
    required this.notifier,
    required this.loadWeather,
  });

  /// The name from the form, given to this screen by app_flow.dart.
  final String name;

  /// The object that holds the entries. This screen hands it on to the
  /// detail screen and the form screen.
  final EntriesNotifier notifier;

  /// The function that loads the weather, for the weather line.
  final WeatherLoader loadWeather;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // The state that belongs to this screen alone.
  String _query = '';
  SortOrder _order = SortOrder.newestFirst;

  /// Opens the detail screen for [entry].
  void _openEntry(Entry entry) {
    // The detail screen gets the notifier and the entry's id through its
    // constructor, inside the route's `builder`. It gets the id, not the
    // entry: it asks the notifier for the entry each time it builds.
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) =>
            EntryDetailScreen(notifier: widget.notifier, entryId: entry.id),
      ),
    );
  }

  /// Opens the form screen, empty, for a new entry.
  void _openAddEntry() {
    // No callback comes back from the form screen any more. It gets the
    // notifier, and tells the notifier about the new entry.
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => EntryFormScreen(notifier: widget.notifier),
      ),
    );
  }

  /// Builds the part of the screen under the search field: the entries that
  /// match the search, in the chosen order, or a message when none does.
  Widget _buildEntries() {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final entries = widget.notifier.entries;
    if (entries.isEmpty) {
      // New in step 6: a diary can be empty. It is on the first start,
      // before anything was saved, and after every entry was deleted.
      return Center(
        child: Text(
          'No entries yet. Tap + to write one.',
          style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
      );
    }
    // The list on the screen is not stored: every build computes it. Search
    // first, then sort what is left. The entries themselves never change
    // order.
    final visible = sortEntries(searchEntries(entries, _query), _order);
    if (visible.isEmpty) {
      return Center(
        child: Text(
          'No entries match your search.',
          style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
      );
    }
    // ListView.builder builds a row only when it is about to appear. Flutter
    // calls `itemBuilder` with the index of each row it needs. The padding
    // at the bottom leaves room for the + button.
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final entry = visible[index];
        return EntryCard(entry: entry, onTap: () => _openEntry(entry));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Roznamcha'),
        // `actions` are the buttons at the end of the AppBar.
        actions: [
          // A button that opens a small menu. A tap on an item calls
          // `onSelected` with that item's `value`.
          PopupMenuButton<SortOrder>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            initialValue: _order,
            onSelected: (order) {
              setState(() {
                _order = order;
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: SortOrder.newestFirst,
                child: Text('Newest first'),
              ),
              PopupMenuItem(
                value: SortOrder.oldestFirst,
                child: Text('Oldest first'),
              ),
              PopupMenuItem(
                value: SortOrder.titleAToZ,
                child: Text('Title A to Z'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              'Hi, ${widget.name}',
              style: text.headlineSmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // The weather line loads the weather by itself and shows one of
          // its three states. This screen only hands it the function.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: WeatherLine(loadWeather: widget.loadWeather),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // A plain TextField: nothing to validate, so no Form. `onChanged`
            // runs on every key press, so the list follows the typing.
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search your entries',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
              // A tap anywhere else closes the keyboard.
              onTapOutside: (event) {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              onChanged: (value) {
                setState(() {
                  _query = value;
                });
              },
            ),
          ),
          const SizedBox(height: 12),
          // Expanded gives the list all the height that is left. A list that
          // scrolls needs to know its height.
          Expanded(
            // The ListenableBuilder listens to the notifier. When the
            // notifier tells its listeners, this part of the screen builds
            // again, and only this part.
            child: ListenableBuilder(
              listenable: widget.notifier,
              builder: (context, child) => _buildEntries(),
            ),
          ),
        ],
      ),
      // The round button that floats over the list, bottom right.
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddEntry,
        tooltip: 'Add an entry',
        child: const Icon(Icons.add),
      ),
    );
  }
}
