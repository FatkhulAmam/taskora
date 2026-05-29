import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class EditProfileState {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final contactController = TextEditingController();
  final isLoading = false.obs;
  final nameObs = ''.obs;
}