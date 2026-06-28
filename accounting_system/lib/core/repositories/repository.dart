import '../services/result.dart';

abstract class Repository<T, ID> {
  Future<Result<List<T>>> getAll();
  Future<Result<T>> getById(ID id);
  Future<Result<T>> create(T item);
  Future<Result<T>> update(T item);
  Future<Result<void>> delete(ID id);
}
