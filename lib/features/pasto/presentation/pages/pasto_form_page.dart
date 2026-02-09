import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/connectivity_service.dart';
import '../../domain/entities/pasto_entry.dart';
import '../bloc/pasto_bloc.dart';
import '../cubit/pasto_entries_cubit.dart';
import '../cubit/gemini_cubit.dart';
import 'help_page.dart';
import 'pasto_pending_entries_page.dart';
import 'pasto_remote_entries_page.dart';
import 'settings_page.dart';

class PastoFormPage extends StatefulWidget {
  const PastoFormPage({super.key});

  static const routeName = '/home';

  @override
  State<PastoFormPage> createState() => _PastoFormPageState();
}

class _PastoFormPageState extends State<PastoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _lotController = TextEditingController();
  final _entryController = TextEditingController();
  final _exitController = TextEditingController();
  final _searchController = TextEditingController();
  final _promptController = TextEditingController();
  final _picker = ImagePicker();

  DateTime? _entryTime;
  DateTime? _exitTime;
  Uint8List? _photoBytes;
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    context.read<PastoEntriesCubit>().load();
  }

  @override
  void dispose() {
    _lotController.dispose();
    _entryController.dispose();
    _exitController.dispose();
    _searchController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isEntry}) async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(context: context, initialTime: now);
    if (picked == null) {
      return;
    }
    final today = DateTime.now();
    final selected = DateTime(
      today.year,
      today.month,
      today.day,
      picked.hour,
      picked.minute,
    );
    setState(() {
      if (isEntry) {
        _entryTime = selected;
        _entryController.text = _formatTime(selected);
      } else {
        _exitTime = selected;
        _exitController.text = _formatTime(selected);
      }
    });
  }

  String _formatTime(DateTime time) {
    final isPm = time.hour >= 12;
    var hour12 = time.hour % 12;
    if (hour12 == 0) {
      hour12 = 12;
    }
    final hour = hour12.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final suffix = isPm ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  void _submit() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _entryTime == null || _exitTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos.')),
      );
      return;
    }

    context.read<PastoBloc>().add(
      SaveRequested(
        lotNumber: _lotController.text.trim(),
        entryTime: _entryTime!,
        exitTime: _exitTime!,
        photoBytes: _photoBytes,
      ),
    );
  }

  void _resetForm() {
    _lotController.clear();
    _entryController.clear();
    _exitController.clear();
    setState(() {
      _entryTime = null;
      _exitTime = null;
      _photoBytes = null;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (file == null) {
      return;
    }
    final bytes = await file.readAsBytes();
    if (!mounted) {
      return;
    }
    setState(() {
      _photoBytes = bytes;
    });
  }

  void _showImageSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Tomar foto del pasto'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Seleccionar de galería'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPhotoPreview(Uint8List bytes) {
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
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGeminiSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: BlocBuilder<GeminiCubit, GeminiState>(
          builder: (context, state) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: Color(0xFF1B5E20)),
                      const SizedBox(width: 8),
                      const Text(
                        'Gemini IA',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      Switch(
                        value: state.enabled,
                        onChanged: (value) =>
                            context.read<GeminiCubit>().toggleEnabled(value),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _promptController,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Prompt para Gemini',
                      hintText: 'Ej: Resume el estado del potrero…',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: state.loading
                          ? null
                          : () => context.read<GeminiCubit>().sendPrompt(
                              _promptController.text.trim(),
                            ),
                      icon: state.loading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                      label: Text(
                        state.loading ? 'Enviando...' : 'Enviar a Gemini',
                      ),
                    ),
                  ),
                  if (state.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      state.error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  if (state.lastResponse != null) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Respuesta',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 260),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SingleChildScrollView(
                        child: Text(state.lastResponse!),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _AppDrawer(
        currentRoute: ModalRoute.of(context)?.settings.name,
        onSync: () {
          context.read<PastoBloc>().add(const SyncRequested());
        },
      ),
      appBar: AppBar(
        title: const Text('Inicio', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1B5E20), Color(0xFF7AC663), Color(0xFFFFCF57)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync, color: Colors.white),
            tooltip: 'Sincronizar ahora',
            onPressed: () =>
                context.read<PastoBloc>().add(const SyncRequested()),
          ),
        ],
      ),
      body: BlocListener<PastoBloc, PastoState>(
        listener: (context, state) {
          if (state is PastoSavedOffline) {
            _resetForm();
            context.read<PastoEntriesCubit>().load();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Datos guardados localmente.')),
            );
          }
          if (state is PastoSavedOnline) {
            _resetForm();
            context.read<PastoEntriesCubit>().load();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Datos enviados al servidor.')),
            );
          }
          if (state is PastoSyncSuccess) {
            context.read<PastoEntriesCubit>().load();
            final message = state.syncedCount > 0
                ? 'Sincronización completa: ${state.syncedCount} registros.'
                : 'Sincronización completa: sin pendientes.';
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(message)));
          }
          if (state is PastoConnectivity) {
            setState(() {
              _isOnline = state.status == ConnectionStatus.connected;
            });
          }
          if (state is PastoPermissionDenied) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Permiso de almacenamiento denegado.'),
              ),
            );
          }
          if (state is PastoFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _HeroHeader(
              isOnline: _isOnline,
              onSync: () =>
                  context.read<PastoBloc>().add(const SyncRequested()),
            ),
            const SizedBox(height: 16),
            _QuickActionsRow(
              onAddPhoto: _showImageSourceSheet,
              onSync: () =>
                  context.read<PastoBloc>().add(const SyncRequested()),
              onAI: _showGeminiSheet,
            ),
            const SizedBox(height: 16),
            const _SectionTitle(title: 'Secciones destacadas'),
            const SizedBox(height: 12),
            const _SectionCarousel(),
            const SizedBox(height: 16),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isOnline
                    ? const Color(0xFFE7F2E2)
                    : const Color(0xFFFFF0D5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isOnline
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFFF4B860),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isOnline ? Icons.wifi : Icons.wifi_off,
                    color: _isOnline
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFF4A940),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _isOnline
                          ? 'Estado de sincronización: En línea'
                          : 'Estado de sincronización: Sin señal',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Color(0xFF1F3B27),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Chip(
                  avatar: Icon(
                    _isOnline ? Icons.cloud_done : Icons.cloud_off,
                    size: 18,
                  ),
                  label: Text(_isOnline ? 'En línea' : 'Sin señal'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nuevo registro diario',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _lotController,
                        decoration: const InputDecoration(labelText: 'ID Lote'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa el número de lote.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _entryController,
                              readOnly: true,
                              decoration: const InputDecoration(
                                labelText: 'Hora entrada',
                                suffixIcon: Icon(Icons.access_time),
                              ),
                              onTap: () => _pickTime(isEntry: true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _exitController,
                              readOnly: true,
                              decoration: const InputDecoration(
                                labelText: 'Hora salida',
                                suffixIcon: Icon(Icons.access_time_filled),
                              ),
                              onTap: () => _pickTime(isEntry: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _showImageSourceSheet,
                              icon: const Icon(Icons.photo_camera),
                              label: Text(
                                _photoBytes == null
                                    ? 'Añadir foto'
                                    : 'Cambiar foto',
                              ),
                            ),
                          ),
                          if (_photoBytes != null) ...[
                            const SizedBox(width: 12),
                            IconButton(
                              onPressed: () => setState(() {
                                _photoBytes = null;
                              }),
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Quitar foto',
                            ),
                          ],
                        ],
                      ),
                      if (_photoBytes != null) ...[
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => _showPhotoPreview(_photoBytes!),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              _photoBytes!,
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      BlocBuilder<PastoBloc, PastoState>(
                        builder: (context, state) {
                          final isLoading = state is PastoLoading;
                          return FilledButton.icon(
                            onPressed: isLoading ? null : _submit,
                            icon: isLoading
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.save),
                            label: Text(
                              isLoading ? 'Guardando...' : 'Guardar registro',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              child: ListTile(
                leading: const Icon(Icons.inbox),
                title: const Text('Ver registros pendientes'),
                subtitle: const Text('Guardados localmente sin conexión'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(
                  context,
                ).pushNamed(PastoPendingEntriesPage.routeName),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              child: ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text('Ver registros guardados'),
                subtitle: const Text('Consulta todos los registros en la nube'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(
                  context,
                ).pushNamed(PastoRemoteEntriesPage.routeName),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.isOnline, required this.onSync});

  final bool isOnline;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF7AC663), Color(0xFFFFCF57)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 84,
            width: 84,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: const DecorationImage(
                image: AssetImage('assets/illustrations/avatar_farmer.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, Equipo de campo',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color.fromARGB(255, 255, 255, 255),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Registro diario claro y rápido para agrónomos y biólogos.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF3E5A47),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        isOnline ? 'En línea' : 'Sin señal',
                        style: const TextStyle(color: Color(0xFF1F3B27)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton.icon(
                      onPressed: onSync,
                      icon: const Icon(Icons.cloud_sync, size: 16),
                      label: const Text('Sincronizar'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF1F3B27),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onAddPhoto,
    required this.onSync,
    required this.onAI,
  });

  final VoidCallback onAddPhoto;
  final VoidCallback onSync;
  final VoidCallback onAI;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            title: 'Nueva captura',
            subtitle: 'Foto de pasto',
            icon: Icons.camera_alt,
            onTap: onAddPhoto,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: BlocBuilder<GeminiCubit, GeminiState>(
            builder: (context, state) {
              return _QuickActionCard(
                title: 'Inteligencia Artificial',
                subtitle: state.enabled ? 'IA activa' : 'Activar modo IA',
                icon: Icons.auto_awesome,
                onTap: onAI,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color.fromARGB(255, 255, 255, 255),
          border: Border.all(color: const Color(0xFFC9D9C3)),
        ),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF1B5E20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF4A6A54),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _SectionCarousel extends StatelessWidget {
  const _SectionCarousel();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.15,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        _SectionCard(
          title: 'Estado del potrero',
          subtitle: 'Observa cobertura y vigor',
          icon: Icons.eco,
          assetPath: 'assets/illustrations/pasto_field.png',
        ),
        _SectionCard(
          title: 'Bitácora diaria',
          subtitle: 'Rutina de entrada/salida',
          icon: Icons.book,
          assetPath: 'assets/illustrations/pasto_journal.png',
        ),
        _SectionCard(
          title: 'Fotos de campo',
          subtitle: 'Seguimiento visual',
          icon: Icons.photo_library,
          assetPath: 'assets/illustrations/pasto_gallery.png',
        ),
        _SectionCard(
          title: 'Clima y suelo',
          subtitle: 'Notas rápidas',
          icon: Icons.cloud,
          assetPath: 'assets/illustrations/pasto_weather.png',
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.assetPath,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC9D9C3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              assetPath,
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.05),
                    Colors.black.withOpacity(0.55),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: const Color(0xFF2E7D32), size: 20),
                  ),
                  const Spacer(),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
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
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: entry.photoBytes == null
            ? const CircleAvatar(child: Icon(Icons.grass))
            : CircleAvatar(backgroundImage: MemoryImage(entry.photoBytes!)),
        title: Text('Lote ${entry.lotNumber}'),
        subtitle: Text(
          '${_formatDate(entry.createdAt)} • Entrada ${_formatTime(entry.entryTime)} • Salida ${_formatTime(entry.exitTime)}',
        ),
        trailing: const Chip(label: Text('Pendiente')),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({required this.onSync, required this.currentRoute});

  final VoidCallback onSync;
  final String? currentRoute;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF7AC663), Color(0xFFFFCF57)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.grass, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'PastoApp',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'El pulso de tu tierra, con o sin señal',
                            style: TextStyle(color: Color(0xFFF2FFF0)),
                            softWrap: true,
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: Color(0xFFDDEBD8), height: 24),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _DrawerItem(
                      icon: Icons.dashboard,
                      label: 'Inicio',
                      isActive:
                          currentRoute == PastoFormPage.routeName ||
                          currentRoute == null,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    ExpansionTile(
                      leading: const Icon(Icons.folder, color: Colors.white),
                      title: const Text(
                        'Registros',
                        style: TextStyle(color: Colors.white),
                      ),
                      iconColor: Colors.white,
                      collapsedIconColor: Color(0xFFF2FFF0),
                      childrenPadding: const EdgeInsets.only(left: 16),
                      children: [
                        _DrawerItem(
                          icon: Icons.add,
                          label: 'Nuevo registro',
                          isActive:
                              currentRoute == PastoFormPage.routeName ||
                              currentRoute == null,
                          onTap: () => Navigator.of(context).pop(),
                          dense: true,
                        ),
                        _DrawerItem(
                          icon: Icons.list_alt,
                          label: 'Registros guardados',
                          isActive:
                              currentRoute == PastoRemoteEntriesPage.routeName,
                          onTap: () {
                            Navigator.of(context).pop();
                            Navigator.of(
                              context,
                            ).pushNamed(PastoRemoteEntriesPage.routeName);
                          },
                          dense: true,
                        ),
                        _DrawerItem(
                          icon: Icons.inbox,
                          label: 'Registros pendientes',
                          isActive:
                              currentRoute == PastoPendingEntriesPage.routeName,
                          onTap: () {
                            Navigator.of(context).pop();
                            Navigator.of(
                              context,
                            ).pushNamed(PastoPendingEntriesPage.routeName);
                          },
                          dense: true,
                        ),
                      ],
                    ),
                    _DrawerItem(
                      icon: Icons.cloud_sync,
                      label: 'Sincronizar ahora',
                      isActive: false,
                      onTap: () {
                        Navigator.of(context).pop();
                        onSync();
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.settings,
                      label: 'Configuración',
                      isActive: currentRoute == SettingsPage.routeName,
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pushNamed(SettingsPage.routeName);
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.help_outline,
                      label: 'Ayuda',
                      isActive: currentRoute == HelpPage.routeName,
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pushNamed(HelpPage.routeName);
                      },
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'PastoApp • v1.0',
                  style: TextStyle(
                    color: Color(0xFF1B5E20),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.dense = false,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.white.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: dense ? 6 : 10,
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (isActive)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFCF57),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
