import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../core/services/auth_service.dart';
import 'login_state.dart';

class LoginLogic extends GetxController {
  final LoginState state = LoginState();
  final _auth = AuthService();

  final _emailRegex = RegExp(r'^[\w.-]+@[\w.-]+\.[a-zA-Z]{2,}$');

  String? validateEmail(String val) {
    if (val.trim().isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!_emailRegex.hasMatch(val.trim())) {
      return 'Format email tidak valid (contoh: user@email.com)';
    }
    return null;
  }

  String? validatePassword(String val) {
    if (val.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    if (val.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  void onEmailChanged(String val) {
    state.email.value = val;
    if (state.emailError.value != null) {
      state.emailError.value = validateEmail(val);
    }
  }

  void onPasswordChanged(String val) {
    state.password.value = val;
    if (state.passwordError.value != null) {
      state.passwordError.value = validatePassword(val);
    }
  }

  void toggleObscure() => state.isObscure.toggle();

  bool _validateAll() {
    state.emailError.value = validateEmail(state.email.value);
    state.passwordError.value = validatePassword(state.password.value);
    return state.emailError.value == null && state.passwordError.value == null;
  }

  void login() async {
    if (!_validateAll()) return;
    if (state.email.value.isEmpty || state.password.value.isEmpty) {
      Get.snackbar("Error", "Email & Password wajib diisi");
      return;
    }

    state.isLoading.value = true;

    try {
      await _auth.login(
        state.email.value.trim(),
        state.password.value.trim(),
      );

      final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      final role = doc['role'];

      if (role == 'pm') {
        Get.offAllNamed('/main');
      } else if (role == 'stakeholder') {
        Get.offAllNamed('/main');
      }

    } on FirebaseAuthException catch (e) {
      String message = 'Login gagal';
      if (e.code == 'user-not-found') message = 'Email tidak ditemukan';
      if (e.code == 'wrong-password') message = 'Password salah';
      if (e.code == 'invalid-credential') message = 'Email atau password salah';
      Get.snackbar("Error", message);

    } catch (e) {
      Get.snackbar("Error", "Terjadi kesalahan, coba lagi");

    } finally {
      state.isLoading.value = false;
    }
  }
}
