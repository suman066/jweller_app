import 'package:firebase_auth/firebase_auth.dart' as firebase;

import '../../../app/domain/core/value_objects.dart';
import '../../../profile/domain/value_objects.dart';
import '../../domain/user.dart';

class FirebaseUserMapper {
  AppUser? toDomain(firebase.User? firebaseUser) {
    if (firebaseUser == null) {
      return null;
    } else {
      AppUser.uniqueId = UniqueId.fromUniqueString(firebaseUser.uid);
      AppUser.name = StringSingleLine(firebaseUser.displayName ?? '');
      // AppUser.emailAddress = EmailAddress(firebaseUser.email ?? '');
      AppUser.phoneNumber = PhoneNumber(firebaseUser.phoneNumber ?? '');
      AppUser.photoUrl = firebaseUser.photoURL ?? '';
      return AppUser();
    }
  }
}
