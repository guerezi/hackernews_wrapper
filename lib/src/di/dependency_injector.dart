import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../app/pages/home/home_controller.dart';
import '../app/pages/story_detail/story_detail_controller.dart';
import '../data/datasources/hacker_news_api.dart';
import '../data/datasources/remote/hacker_news_api_impl.dart';
import '../data/datasources/remote/story_ids_cache.dart';
import '../data/repositories/hacker_news_repository_impl.dart';
import '../domain/repositories/i_hacker_news_repository.dart';
import '../domain/usecases/get_comments_usecase.dart';
import '../domain/usecases/get_stories_usecase.dart';

final getIt = GetIt.instance;

void setupInjector() {
  // External
  getIt.registerLazySingleton<Dio>(() => Dio());

  // Caches
  getIt.registerLazySingleton<StoryIdsCache>(() => InMemoryStoryIdsCache());

  // Data Sources
  getIt.registerLazySingleton<HackerNewsApi>(
    () => HackerNewsApiImpl(dio: getIt(), cache: getIt()),
  );

  // Repositories
  getIt.registerLazySingleton<IHackerNewsRepository>(
    () => HackerNewsRepositoryImpl(api: getIt()),
  );

  // Use Cases
  getIt.registerFactory<GetStoriesUseCase>(() => GetStoriesUseCase(getIt()));
  getIt.registerFactory<GetCommentsUseCase>(() => GetCommentsUseCase(getIt()));

  // Controllers
  getIt.registerFactory<HomeController>(() => HomeController(getIt()));
  getIt.registerFactory<StoryDetailController>(
    () => StoryDetailController(getIt()),
  );
}
