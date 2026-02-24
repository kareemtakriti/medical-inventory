import 'package:medical_inventory/sqldb.dart';

abstract class AbstractController<T>  {
  Sqldb db = Sqldb();
  Future<List<T>> getAll();
  Future<T?> get(int id);
  Future<int> insert(T data);
  Future<int> update(T data);
  Future<int> delete(int id);
}