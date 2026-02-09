import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  static const routeName = '/settings';

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _autoSync = true;
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1B5E20), Color(0xFF7AC663), Color(0xFFFFCF57)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF7AC663), Color(0xFFFFCF57)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.tune, color: Color(0xFF1F3B27)),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Ajustes de captura y sincronización',
                    style: TextStyle(color: Color(0xFF1F3B27), fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: _autoSync,
                  onChanged: (value) {
                    setState(() {
                      _autoSync = value;
                    });
                  },
                  title: const Text('Sincronización automática'),
                  subtitle: const Text('Sube datos al volver a tener señal.'),
                ),
                const Divider(height: 0),
                SwitchListTile(
                  value: _notifications,
                  onChanged: (value) {
                    setState(() {
                      _notifications = value;
                    });
                  },
                  title: const Text('Notificaciones'),
                  subtitle: const Text('Avisos cuando sincroniza y guarda.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.cloud),
                  title: Text('Proveedor de nube'),
                  subtitle: Text('Configurable desde .env'),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.security),
                  title: Text('Seguridad'),
                  subtitle: Text('Datos solo lectura y auditables'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
