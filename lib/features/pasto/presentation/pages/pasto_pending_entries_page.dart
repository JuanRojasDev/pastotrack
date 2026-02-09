import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/pasto_entry.dart';
import '../bloc/pasto_bloc.dart';
import '../cubit/pasto_entries_cubit.dart';

class PastoPendingEntriesPage extends StatefulWidget {
  const PastoPendingEntriesPage({super.key});

  static const routeName = '/pasto-pending';

  @override
  State<PastoPendingEntriesPage> createState() =>
      _PastoPendingEntriesPageState();
}

class _PastoPendingEntriesPageState extends State<PastoPendingEntriesPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<PastoEntriesCubit>().load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registros pendientes')),
      body: BlocListener<PastoBloc, PastoState>(
        listener: (context, state) {
          if (state is PastoSyncSuccess) {
            context.read<PastoEntriesCubit>().load();
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) {
                context.read<PastoEntriesCubit>().search(value);
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Buscar por ID de lote…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<PastoEntriesCubit>().search('');
                          setState(() {});
                        },
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                BlocBuilder<PastoEntriesCubit, PastoEntriesState>(
                  builder: (context, state) {
                    return Chip(
                      avatar: const Icon(Icons.inbox, size: 18),
                      label: Text('Pendientes: ${state.entries.length}'),
                    );
                  },
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () =>
                      context.read<PastoBloc>().add(const SyncRequested()),
                  icon: const Icon(Icons.sync),
                  label: const Text('Sincronizar'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            BlocBuilder<PastoEntriesCubit, PastoEntriesState>(
              builder: (context, state) {
                final entries = state.filteredEntries;
                if (entries.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Theme.of(context).colorScheme.surfaceContainerLow,
                    ),
                    child: const Text('No hay registros pendientes.'),
                  );
                }
                return Column(
                  children: entries
                      .map((entry) => _PendingEntryCard(entry: entry))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingEntryCard extends StatelessWidget {
  const _PendingEntryCard({required this.entry});

  final PastoEntry entry;

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    void showPreview() {
      final bytes = entry.photoBytes;
      if (bytes == null) return;
      showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (context) => Dialog(
          insetPadding: const EdgeInsets.all(16),
          backgroundColor: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Image.memory(bytes, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: entry.photoBytes == null
            ? const CircleAvatar(child: Icon(Icons.grass))
            : GestureDetector(
                onTap: showPreview,
                child: CircleAvatar(
                  backgroundImage: MemoryImage(entry.photoBytes!),
                ),
              ),
        title: Text('Lote ${entry.lotNumber}'),
        subtitle: Text(
          '${_formatDate(entry.createdAt)} • Entrada ${_formatTime(entry.entryTime)} • Salida ${_formatTime(entry.exitTime)}',
        ),
        trailing: const Chip(label: Text('Pendiente')),
      ),
    );
  }
}
