import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Enum for event types
enum TrackedAction { create, archive, delete }

/// Enum for tracked entities
enum TrackedEntity { event, booking }

/// Interface for event tracking
abstract class EventTracker {
  Future<void> track({
    required TrackedAction action,
    required TrackedEntity entity,
    required String entityId,
    Map<String, dynamic>? extraData,
  });
}

/// Implementation using Firestore
class FirebaseEventTracker implements EventTracker {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  FirebaseEventTracker({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : firestore = firestore ?? FirebaseFirestore.instance,
        auth = auth ?? FirebaseAuth.instance;

  @override
  Future<void> track({
    required TrackedAction action,
    required TrackedEntity entity,
    required String entityId,
    Map<String, dynamic>? extraData,
  }) async {
    final user = auth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    final log = {
      'userId': user.uid,
      'userDisplayName': user.displayName?.isNotEmpty == true
          ? user.displayName
          : (user.email ?? user.uid),
      'action': action.name,
      'entity': entity.name,
      'entityId': entityId,
      'timestamp': FieldValue.serverTimestamp(),
      if (extraData != null) ...extraData,
    };
    await firestore.collection('activity_logs').add(log);
  }

  // Helper methods for specific actions
  Future<void> trackCreateEvent(String eventId, {Map<String, dynamic>? extraData}) =>
      track(action: TrackedAction.create, entity: TrackedEntity.event, entityId: eventId, extraData: extraData);

  Future<void> trackArchiveEvent(String eventId, {Map<String, dynamic>? extraData}) =>
      track(action: TrackedAction.archive, entity: TrackedEntity.event, entityId: eventId, extraData: extraData);

  Future<void> trackDeleteEvent(String eventId, {Map<String, dynamic>? extraData}) =>
      track(action: TrackedAction.delete, entity: TrackedEntity.event, entityId: eventId, extraData: extraData);

  Future<void> trackCreateBooking(String bookingId, {Map<String, dynamic>? extraData}) =>
      track(action: TrackedAction.create, entity: TrackedEntity.booking, entityId: bookingId, extraData: extraData);

  Future<void> trackArchiveBooking(String bookingId, {Map<String, dynamic>? extraData}) =>
      track(action: TrackedAction.archive, entity: TrackedEntity.booking, entityId: bookingId, extraData: extraData);

  Future<void> trackDeleteBooking(String bookingId, {Map<String, dynamic>? extraData}) =>
      track(action: TrackedAction.delete, entity: TrackedEntity.booking, entityId: bookingId, extraData: extraData);
}
