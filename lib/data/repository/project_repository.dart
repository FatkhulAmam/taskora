import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/project_model.dart';

class ProjectRepository {
  final _db = FirebaseFirestore.instance;
  final _uid = FirebaseAuth.instance.currentUser!.uid;

  // Stream list project milik user (sebagai member)
  Stream<List<ProjectModel>> getMyProjects() {
    return _db
        .collection('projects')
        .where('members', arrayContains: {'uid': _uid, 'name': FirebaseAuth.instance.currentUser!.displayName ?? '', 'role': 'pm'})
        .where('is_deleted', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => ProjectModel.fromFirestore(doc)).toList());
  }
}