part of 'pasto_entries_cubit.dart';

class PastoEntriesState extends Equatable {
  const PastoEntriesState({required this.entries, required this.query});

  final List<PastoEntry> entries;
  final String query;

  List<PastoEntry> get filteredEntries {
    if (query.trim().isEmpty) {
      return entries;
    }
    final normalized = query.trim().toLowerCase();
    return entries
        .where((entry) => entry.lotNumber.toLowerCase().contains(normalized))
        .toList(growable: false);
  }

  PastoEntriesState copyWith({List<PastoEntry>? entries, String? query}) {
    return PastoEntriesState(
      entries: entries ?? this.entries,
      query: query ?? this.query,
    );
  }

  @override
  List<Object?> get props => [entries, query];
}
