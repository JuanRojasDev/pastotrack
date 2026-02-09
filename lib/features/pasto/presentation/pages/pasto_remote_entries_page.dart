import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../domain/entities/pasto_entry.dart';
import '../../domain/usecases/get_remote_entries.dart';

class PastoRemoteEntriesPage extends StatefulWidget {
  const PastoRemoteEntriesPage({super.key});

  static const routeName = '/pasto-entries';

  @override
  State<PastoRemoteEntriesPage> createState() => _PastoRemoteEntriesPageState();
}

class _PastoRemoteEntriesPageState extends State<PastoRemoteEntriesPage> {
  final _searchController = TextEditingController();
  final _getRemoteEntries = sl<GetRemoteEntries>();
  final _connectivityService = sl<ConnectivityService>();

  List<PastoEntry> _entries = const [];
  bool _loading = true;
  String _query = '';
  String? _error;
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final isConnected = await _connectivityService.isConnected;
      _isOnline = isConnected;
      if (!isConnected) {
        setState(() {
          _entries = const [];
          _loading = false;
        });
        return;
      }
      final entries = await _getRemoteEntries(limit: 100, offset: 0);
      entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      setState(() {
        _entries = entries;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  List<PastoEntry> get _filteredEntries {
    if (_query.trim().isEmpty) return _entries;
    final normalized = _query.trim().toLowerCase();
    return _entries
        .where((e) => e.lotNumber.toLowerCase().contains(normalized))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final entries = _filteredEntries;
    return Scaffold(
      appBar: AppBar(title: const Text('Registros guardados')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: _isOnline
                  ? const Color(0xFFE7F2E2)
                  : const Color(0xFFFFF0D5),
              border: Border.all(
                color: _isOnline
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFFF4B860),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _isOnline ? Icons.cloud_done : Icons.wifi_off,
                  color: _isOnline
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFFF4A940),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isOnline
                        ? 'Mostrando registros del servidor.'
                        : 'Sin conexion: no se pueden cargar registros guardados.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() {
              _query = value;
            }),
            decoration: InputDecoration(
              hintText: 'Buscar por ID de lote…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _query = '';
                        });
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Chip(
                avatar: const Icon(Icons.list, size: 18),
                label: Text('Total: ${entries.length}'),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Actualizar'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surfaceContainerLow,
              ),
              child: Text(_error!),
            )
          else if (entries.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surfaceContainerLow,
              ),
              child: const Text('No hay registros guardados.'),
            )
          else
            Column(
              children: entries
                  .map((entry) => _EntryCard(entry: entry))
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});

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
        builder: (context) {
          return Dialog(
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
          );
        },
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
        trailing: const Chip(label: Text('Guardado')),
      ),
    );
  }
}
