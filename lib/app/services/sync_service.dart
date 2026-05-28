import 'dart:async';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:isar/isar.dart';
import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/company_model.dart';
import '../data/models/project_model.dart';
import '../data/models/contact_model.dart';
import 'isar_service.dart';
import 'auth_service.dart';

/// Background GetxService that watches connectivity and flushes unsynced
/// Isar records to Supabase whenever the device comes online.
class SyncService extends GetxService {
  final _log = Logger();
  final _supabase = Supabase.instance.client;

  late Isar _isar;
  late AuthService _auth;

  final RxBool isSyncing = false.obs;
  final Rx<DateTime?> lastSyncAt = Rx<DateTime?>(null);

  StreamSubscription? _connectivitySub;

  Future<SyncService> init() async {
    _isar = Get.find<IsarService>().isar;
    _auth = Get.find<AuthService>();

    _connectivitySub = Connectivity()
        .onConnectivityChanged
        .listen((results) {
      final online = !results.contains(ConnectivityResult.none);
      if (online) _runSync();
    });

    return this;
  }

  Future<void> _runSync() async {
    if (isSyncing.value || !_auth.isLoggedIn) return;
    isSyncing.value = true;
    try {
      await Future.wait([
        _syncCompanies(),
        _syncProjects(),
        _syncContacts(),
      ]);
      lastSyncAt.value = DateTime.now();
    } catch (e) {
      _log.e('Sync failed: $e');
    } finally {
      isSyncing.value = false;
    }
  }

  Future<void> triggerManualSync() => _runSync();

  // ---------------------------------------------------------------------------
  // Per-collection sync helpers
  // ---------------------------------------------------------------------------

  Future<void> _syncCompanies() async {
    final unsynced = await _isar.companyModels
        .filter()
        .isSyncedEqualTo(false)
        .isDeletedEqualTo(false)
        .findAll();

    for (final c in unsynced) {
      final payload = c.toJson();
      if (c.remoteId == null) {
        final res = await _supabase
            .from('companies')
            .insert(payload)
            .select('id')
            .single();
        await _isar.writeTxn(() async {
          c.remoteId = res['id'] as String;
          c.isSynced = true;
          await _isar.companyModels.put(c);
        });
      } else {
        await _supabase
            .from('companies')
            .upsert(payload, onConflict: 'id');
        await _isar.writeTxn(() async {
          c.isSynced = true;
          await _isar.companyModels.put(c);
        });
      }
    }
  }

  Future<void> _syncProjects() async {
    final unsynced = await _isar.projectModels
        .filter()
        .isSyncedEqualTo(false)
        .isDeletedEqualTo(false)
        .findAll();

    for (final p in unsynced) {
      final payload = p.toJson();
      if (p.remoteId == null) {
        final res = await _supabase
            .from('projects')
            .insert(payload)
            .select('id')
            .single();
        await _isar.writeTxn(() async {
          p.remoteId = res['id'] as String;
          p.isSynced = true;
          await _isar.projectModels.put(p);
        });
      } else {
        await _supabase.from('projects').upsert(payload, onConflict: 'id');
        await _isar.writeTxn(() async {
          p.isSynced = true;
          await _isar.projectModels.put(p);
        });
      }
    }
  }

  Future<void> _syncContacts() async {
    final unsynced = await _isar.contactModels
        .filter()
        .isSyncedEqualTo(false)
        .isDeletedEqualTo(false)
        .findAll();

    for (final c in unsynced) {
      final payload = c.toJson();
      if (c.remoteId == null) {
        final res = await _supabase
            .from('contacts')
            .insert(payload)
            .select('id')
            .single();
        await _isar.writeTxn(() async {
          c.remoteId = res['id'] as String;
          c.isSynced = true;
          await _isar.contactModels.put(c);
        });
      } else {
        await _supabase.from('contacts').upsert(payload, onConflict: 'id');
        await _isar.writeTxn(() async {
          c.isSynced = true;
          await _isar.contactModels.put(c);
        });
      }
    }
  }

  @override
  void onClose() {
    _connectivitySub?.cancel();
    super.onClose();
  }
}
