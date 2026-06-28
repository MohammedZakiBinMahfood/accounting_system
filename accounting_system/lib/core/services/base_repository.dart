import 'package:supabase_flutter/supabase_flutter.dart';
import 'result.dart';
import 'failure.dart';

class BaseRepository {
  const BaseRepository();

  Future<Result<T>> execute<T>(Future<T> Function() action) async {
    try {
      final result = await action();
      return Result.success(result);
    } on PostgrestException catch (e) {
      return Result.failure(
        Failure(
          message: e.message,
          code: e.code,
          exception: e,
        ),
      );
    } on AuthException catch (e) {
      return Result.failure(
        Failure(
          message: e.message,
          code: e.statusCode,
          exception: e,
        ),
      );
    } catch (e) {
      return Result.failure(
        Failure(
          message: e.toString(),
          exception: e,
        ),
      );
    }
  }

  Future<Result<List<T>>> executeList<T>(Future<List<T>> Function() action) async {
    try {
      final result = await action();
      return Result.success(result);
    } on PostgrestException catch (e) {
      return Result.failure(
        Failure(
          message: e.message,
          code: e.code,
          exception: e,
        ),
      );
    } on AuthException catch (e) {
      return Result.failure(
        Failure(
          message: e.message,
          code: e.statusCode,
          exception: e,
        ),
      );
    } catch (e) {
      return Result.failure(
        Failure(
          message: e.toString(),
          exception: e,
        ),
      );
    }
  }
}
