import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../models/activity.dart';
import 'providers.dart';

final AsyncNotifierProvider<ActivitiesController, List<Activity>>
    activitiesControllerProvider =
    AsyncNotifierProvider<ActivitiesController, List<Activity>>(
  ActivitiesController.new,
);

class ActivitiesController extends AsyncNotifier<List<Activity>> {
  late final ApiClient _api;

  @override
  Future<List<Activity>> build() async {
    _api = ref.read(apiClientProvider);
    return _fetch();
  }

  Future<List<Activity>> _fetch() async {
    try {
      final Response<dynamic> res =
          await _api.dio.get<dynamic>('/api/v1/activities');
      final List<dynamic> list = _asList(res.data);
      return list
          .whereType<Map<String, dynamic>>()
          .map(Activity.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue<List<Activity>>.loading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> add(Activity activity) async {
    final List<Activity> current = state.valueOrNull ?? <Activity>[];
    state = AsyncValue<List<Activity>>.data(<Activity>[activity, ...current]);

    try {
      await _api.dio.post<dynamic>(
        '/api/v1/activities',
        data: activity.toJson(),
      );
    } on DioException catch (e) {
      state = AsyncValue<List<Activity>>.data(current);
      throw ApiException.fromDio(e);
    }
  }

  Future<void> delete(String id) async {
    final List<Activity> current = state.valueOrNull ?? <Activity>[];
    state = AsyncValue<List<Activity>>.data(
      current.where((Activity a) => a.id != id).toList(growable: false),
    );

    try {
      await _api.dio.delete<dynamic>('/api/v1/activities/$id');
    } on DioException catch (e) {
      state = AsyncValue<List<Activity>>.data(current);
      throw ApiException.fromDio(e);
    }
  }

  static List<dynamic> _asList(dynamic data) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic> && data['items'] is List<dynamic>) {
      return data['items'] as List<dynamic>;
    }
    return const <dynamic>[];
  }
}
