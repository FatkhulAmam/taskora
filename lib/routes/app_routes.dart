import 'package:get/get.dart';
import 'package:taskora/features/home/home_binding.dart';
import 'package:taskora/features/main/main_binding.dart';
import 'package:taskora/features/main/main_page.dart';
import 'package:taskora/features/prediction/prediction_binding.dart';
import 'package:taskora/features/prediction/prediction_page.dart';
import 'package:taskora/features/profile/edit_profile/edit_profile_page.dart';
import 'package:taskora/features/profile/profile_binding.dart';
import 'package:taskora/features/project/create_edit_project/create_edit_project_page.dart';
import 'package:taskora/features/project/detail_project/detail_project_page.dart';
import 'package:taskora/features/project/project_binding.dart';
import 'package:taskora/features/task/create_edit_task/create_edit_task_page.dart';
import 'package:taskora/features/task/task_binding.dart';
import 'package:taskora/features/task/task_detail/task_detail_page.dart';
import 'package:taskora/features/task/task_list/task_list_page.dart';

import '../core/utils/auth_middleware.dart';
import '../features/auth/login_binding.dart';
import '../features/auth/login_page.dart';
import '../features/home/home_page.dart';
import '../features/splash/splash_logic.dart';
import '../features/splash/splash_page.dart';

class Routes {
  static const SPLASH = '/';
  static const LOGIN = '/login';
  static const MAIN = '/main';
  static const HOME = '/home';
  static const NOTIF = '/notif';

  static const CE_PROJECT = '/create_edit_project';
  static const DETAIL_PROJECT = '/detail_Project';

  static const TASK_DETAIL = '/task_detail';
  static const CE_TASK = '/create_edit_task';
  static const TASK_LIST = '/task_list';

  static const PREDIC = '/prediction';

  static const EDIT_PROFILE = '/edit_profile';
}

class AppPages {
  static final pages = [
    GetPage(
      name: Routes.SPLASH,
      page: () => SplashPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => SplashLogic())),
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => LoginPage(),
      binding: LoginBinding(),
    ),

    GetPage(
      name: Routes.MAIN,
      page: () => MainPage(),
      binding: MainBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.HOME,
      page: () => HomePage(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware()],
    ),

    GetPage(
      name: Routes.CE_PROJECT,
      page: () => CreateEditProjectPage(),
      binding: ProjectBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.DETAIL_PROJECT,
      page: () => DetailProjectPage(),
      binding: ProjectBinding(),
      middlewares: [AuthMiddleware()],
    ),

    GetPage(
      name: Routes.TASK_LIST,
      page: () => TaskListPage(),
      binding: TaskBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.CE_TASK,
      page: () => CreateEditTaskPage(),
      binding: TaskBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.TASK_DETAIL,
      page: () => TaskDetailPage(),
      binding: TaskBinding(),
      middlewares: [AuthMiddleware()],
    ),

    GetPage(
      name: Routes.PREDIC,
      page: () => PredictionPage(),
      binding: PredictionBinding(),
      middlewares: [AuthMiddleware()],
    ),

    GetPage(
      name: Routes.EDIT_PROFILE,
      page: () => EditProfilePage(),
      binding: ProfileBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
