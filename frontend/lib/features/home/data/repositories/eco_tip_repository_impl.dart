import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../eco_tips/domain/entities/eco_tip_entity.dart';
import '../../../eco_tips/domain/repositories/eco_tip_repository.dart';
import '../datasources/eco_tip_remote_datasource.dart';

class EcoTipRepositoryImpl implements EcoTipRepository {
  final EcoTipRemoteDataSource remoteDataSource;

  EcoTipRepositoryImpl(this.remoteDataSource);

  EcoTipEntity _toEntity(dynamic json) {
    final map = json as Map<String, dynamic>;
    return EcoTipEntity(
      id: map['id'] as int,
      title: map['title'] as String? ?? 'Tips Ramah Lingkungan',
      description: map['description'] as String? ?? '',
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      isActive: map['is_active'] as bool? ?? true,
    );
  }

  List<EcoTipEntity> _toEntityList(dynamic json) {
    final list = json as List<dynamic>? ?? const [];
    return list.map(_toEntity).toList();
  }

  @override
  Future<Either<Failure, List<EcoTipEntity>>> getTips() async {
    try {
      final response = await remoteDataSource.getTips();
      return Right(_toEntityList(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<EcoTipEntity>>> getAdminTips() async {
    try {
      final response = await remoteDataSource.getAdminTips();
      return Right(_toEntityList(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, EcoTipEntity>> createTip({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async {
    try {
      final response = await remoteDataSource.createTip(
        title: title,
        description: description,
        sortOrder: sortOrder,
        isActive: isActive,
      );
      return Right(_toEntity(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, EcoTipEntity>> updateTip({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async {
    try {
      final response = await remoteDataSource.updateTip(
        id: id,
        title: title,
        description: description,
        sortOrder: sortOrder,
        isActive: isActive,
      );
      return Right(_toEntity(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTip(int id) async {
    try {
      await remoteDataSource.deleteTip(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
