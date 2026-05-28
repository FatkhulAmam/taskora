import 'package:get/get.dart';

class LoginState {
  var email = ''.obs;
  var password = ''.obs;

  final emailError    = RxnString();
  final passwordError = RxnString();

  var isLoading = false.obs;

  RxBool isObscure = false.obs;
}
