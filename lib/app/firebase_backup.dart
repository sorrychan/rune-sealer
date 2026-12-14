/// [ProgressBackup]의 Firebase 구현: 익명 로그인 + Firestore 문서 하나(`progress/{uid}`).
/// 로그인 화면은 없다. 처음 실행할 때 익명 계정이 만들어지고, 같은 기기·브라우저에서는 그 계정이 이어진다.
/// 접근 규칙은 저장소 루트의 firestore.rules (본인 문서만 읽고 쓴다).
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'backup_sync.dart';

class FirebaseBackup implements ProgressBackup {
  final DocumentReference<Map<String, dynamic>> _doc;
  FirebaseBackup._(this._doc);

  /// 네트워크가 느리거나 끊겼을 때 기다리는 한도. 넘기면 실패로 치고 다음 기회에 다시 한다.
  static const timeout = Duration(seconds: 20);

  static Future<FirebaseBackup> connect(FirebaseOptions options) async {
    await Firebase.initializeApp(options: options);
    final auth = FirebaseAuth.instance;
    // currentUser 는 웹에서 저장된 로그인을 되살리기 전에 null 일 수 있다. 첫 상태 알림을 기다린다.
    final user = await auth.authStateChanges().first.timeout(timeout) ??
        (await auth.signInAnonymously().timeout(timeout)).user!;
    return FirebaseBackup._(FirebaseFirestore.instance.collection('progress').doc(user.uid));
  }

  @override
  Future<Map<String, Object?>?> load() async => (await _doc.get().timeout(timeout)).data();

  @override
  Future<void> save(Map<String, Object?> data) =>
      _doc.set({...data, 'updatedAt': FieldValue.serverTimestamp()}).timeout(timeout);
}
