import 'package:isar/isar.dart';
import '../../domain/repositories/contact_repository.dart';
import '../../data/models/contact_model.dart';
import '../../services/isar_service.dart';

class ContactRepositoryImpl implements ContactRepository {
  final IsarService _isarService;
  Isar get _db => _isarService.isar;

  ContactRepositoryImpl(this._isarService);

  @override
  Future<List<ContactModel>> getByCompany(String companyRemoteId) =>
      _db.contactModels
          .filter()
          .companyRemoteIdEqualTo(companyRemoteId)
          .isDeletedEqualTo(false)
          .sortByName()
          .findAll();

  @override
  Future<ContactModel?> getById(int localId) =>
      _db.contactModels.get(localId);

  @override
  Future<int> save(ContactModel contact) async {
    late int savedId;
    await _db.writeTxn(() async {
      savedId = await _db.contactModels.put(contact);
    });
    return savedId;
  }

  @override
  Future<void> softDelete(int localId) async {
    await _db.writeTxn(() async {
      final contact = await _db.contactModels.get(localId);
      if (contact != null) {
        contact.isDeleted = true;
        contact.isSynced = false;
        contact.updatedAt = DateTime.now();
        await _db.contactModels.put(contact);
      }
    });
  }

  @override
  Stream<List<ContactModel>> watchByCompany(String companyRemoteId) =>
      _db.contactModels
          .filter()
          .companyRemoteIdEqualTo(companyRemoteId)
          .isDeletedEqualTo(false)
          .watch(fireImmediately: true);
}
