import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../services/sync_service.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthService>();
    final sync = Get.find<SyncService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          Obx(() => ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(auth.currentUser.value?.email ?? 'Not logged in'),
                subtitle: Text(auth.userRole.value.name.capitalizeFirst ?? ''),
              )),
          const Divider(),
          Obx(() => ListTile(
                leading: const Icon(Icons.sync),
                title: const Text('Sync Status'),
                subtitle: Text(sync.isSyncing.value
                    ? 'Syncing…'
                    : sync.lastSyncAt.value != null
                        ? 'Last sync: ${sync.lastSyncAt.value}'
                        : 'Not yet synced'),
                trailing: sync.isSyncing.value
                    ? const CircularProgressIndicator()
                    : IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: sync.triggerManualSync,
                      ),
              )),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await auth.signOut();
              Get.offAllNamed('/login');
            },
          ),
        ],
      ),
    );
  }
}
