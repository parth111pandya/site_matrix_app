import '../../data/models/contact_model.dart';

abstract class ContactRepository {
  Future<List<ContactModel>> getByCompany(String companyRemoteId);
  Future<ContactModel?> getById(int localId);
  Future<int> save(ContactModel contact);
  Future<void> softDelete(int localId);
  Stream<List<ContactModel>> watchByCompany(String companyRemoteId);
}
