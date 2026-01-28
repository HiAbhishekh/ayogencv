import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

/// Central API service for both vendor and client apps
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collection references
  CollectionReference get _users => _firestore.collection('users');
  CollectionReference get _vendors => _firestore.collection('vendors');
  CollectionReference get _portfolio => _firestore.collection('portfolio');
  CollectionReference get _events => _firestore.collection('events');
  CollectionReference get _bookings => _firestore.collection('bookings');
  CollectionReference get _reviews => _firestore.collection('reviews');
  CollectionReference get _quotations => _firestore.collection('quotations');
  CollectionReference get _notifications =>
      _firestore.collection('notifications');
  CollectionReference get _messages => _firestore.collection('messages');

  // Authentication methods
  Future<User?> getCurrentUser() async {
    return _auth.currentUser;
  }

  Future<bool> isUserAuthenticated() async {
    return _auth.currentUser != null;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // User management
  Future<DocumentSnapshot> getUser(String userId) async {
    return await _users.doc(userId).get();
  }

  Future<void> createUser(Map<String, dynamic> userData) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _users.doc(user.uid).set(userData);
    }
  }

  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    await _users.doc(userId).update(updates);
  }

  // Vendor management
  Future<QuerySnapshot> getVendors({
    String? category,
    String? city,
    bool? isVerified,
    int? limit,
  }) async {
    Query query = _vendors;

    if (category != null) {
      query = query.where('businessInfo.category', isEqualTo: category);
    }

    if (city != null) {
      query = query.where('contactInfo.address.city', isEqualTo: city);
    }

    if (isVerified != null) {
      query = query.where('verification.isVerified', isEqualTo: isVerified);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.get();
  }

  Future<DocumentSnapshot> getVendor(String vendorId) async {
    return await _vendors.doc(vendorId).get();
  }

  Future<void> createVendor(Map<String, dynamic> vendorData) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _vendors.doc(user.uid).set(vendorData);
    }
  }

  Future<void> updateVendor(
    String vendorId,
    Map<String, dynamic> updates,
  ) async {
    await _vendors.doc(vendorId).update(updates);
  }

  // Portfolio management
  Future<QuerySnapshot> getPortfolioItems({
    String? vendorId,
    String? category,
    bool? isPublic,
    int? limit,
  }) async {
    Query query = _portfolio;

    if (vendorId != null) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }

    if (isPublic != null) {
      query = query.where('metadata.isPublic', isEqualTo: isPublic);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.orderBy('createdAt', descending: true).get();
  }

  Future<DocumentSnapshot> getPortfolioItem(String itemId) async {
    return await _portfolio.doc(itemId).get();
  }

  Future<String> createPortfolioItem(Map<String, dynamic> itemData) async {
    final docRef = await _portfolio.add(itemData);
    return docRef.id;
  }

  Future<void> updatePortfolioItem(
    String itemId,
    Map<String, dynamic> updates,
  ) async {
    await _portfolio.doc(itemId).update(updates);
  }

  Future<void> deletePortfolioItem(String itemId) async {
    await _portfolio.doc(itemId).delete();
  }

  // Event management
  Future<QuerySnapshot> getEvents({
    String? vendorId,
    String? category,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    Query query = _events;

    if (vendorId != null) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    if (startDate != null) {
      query = query.where(
        'schedule.startDate',
        isGreaterThanOrEqualTo: startDate,
      );
    }

    if (endDate != null) {
      query = query.where('schedule.endDate', isLessThanOrEqualTo: endDate);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.orderBy('schedule.startDate', descending: false).get();
  }

  Future<DocumentSnapshot> getEvent(String eventId) async {
    return await _events.doc(eventId).get();
  }

  Future<String> createEvent(Map<String, dynamic> eventData) async {
    final docRef = await _events.add(eventData);
    return docRef.id;
  }

  Future<void> updateEvent(String eventId, Map<String, dynamic> updates) async {
    await _events.doc(eventId).update(updates);
  }

  Future<void> deleteEvent(String eventId) async {
    await _events.doc(eventId).delete();
  }

  // Booking management
  Future<QuerySnapshot> getBookings({
    String? clientId,
    String? vendorId,
    String? status,
    int? limit,
  }) async {
    Query query = _bookings;

    if (clientId != null) {
      query = query.where('clientId', isEqualTo: clientId);
    }

    if (vendorId != null) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.orderBy('createdAt', descending: true).get();
  }

  Future<DocumentSnapshot> getBooking(String bookingId) async {
    return await _bookings.doc(bookingId).get();
  }

  Future<String> createBooking(Map<String, dynamic> bookingData) async {
    final docRef = await _bookings.add(bookingData);
    return docRef.id;
  }

  Future<void> updateBooking(
    String bookingId,
    Map<String, dynamic> updates,
  ) async {
    await _bookings.doc(bookingId).update(updates);
  }

  // Review management
  Future<QuerySnapshot> getReviews({
    String? vendorId,
    String? clientId,
    int? limit,
  }) async {
    Query query = _reviews;

    if (vendorId != null) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }

    if (clientId != null) {
      query = query.where('clientId', isEqualTo: clientId);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.orderBy('createdAt', descending: true).get();
  }

  Future<DocumentSnapshot> getReview(String reviewId) async {
    return await _reviews.doc(reviewId).get();
  }

  Future<String> createReview(Map<String, dynamic> reviewData) async {
    final docRef = await _reviews.add(reviewData);
    return docRef.id;
  }

  Future<void> updateReview(
    String reviewId,
    Map<String, dynamic> updates,
  ) async {
    await _reviews.doc(reviewId).update(updates);
  }

  // Quotation management
  Future<QuerySnapshot> getQuotations({
    String? clientId,
    String? vendorId,
    String? status,
    int? limit,
  }) async {
    Query query = _quotations;

    if (clientId != null) {
      query = query.where('clientId', isEqualTo: clientId);
    }

    if (vendorId != null) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.orderBy('createdAt', descending: true).get();
  }

  Future<DocumentSnapshot> getQuotation(String quotationId) async {
    return await _quotations.doc(quotationId).get();
  }

  Future<String> createQuotation(Map<String, dynamic> quotationData) async {
    final docRef = await _quotations.add(quotationData);
    return docRef.id;
  }

  Future<void> updateQuotation(
    String quotationId,
    Map<String, dynamic> updates,
  ) async {
    await _quotations.doc(quotationId).update(updates);
  }

  // File upload methods
  Future<String> uploadFile(File file, String path) async {
    final ref = _storage.ref().child(path);
    final uploadTask = ref.putFile(file);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<String> uploadBytes(List<int> bytes, String path) async {
    final ref = _storage.ref().child(path);
    final uploadTask = ref.putData(bytes);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> deleteFile(String path) async {
    final ref = _storage.ref().child(path);
    await ref.delete();
  }

  // Search methods
  Future<QuerySnapshot> searchVendors(String query) async {
    return await _vendors
        .where('businessInfo.name', isGreaterThanOrEqualTo: query)
        .where('businessInfo.name', isLessThan: query + 'z')
        .get();
  }

  Future<QuerySnapshot> searchPortfolioItems(String query) async {
    return await _portfolio
        .where('title', isGreaterThanOrEqualTo: query)
        .where('title', isLessThan: query + 'z')
        .get();
  }

  Future<QuerySnapshot> searchEvents(String query) async {
    return await _events
        .where('title', isGreaterThanOrEqualTo: query)
        .where('title', isLessThan: query + 'z')
        .get();
  }

  // Real-time listeners
  Stream<QuerySnapshot> listenToVendors({
    String? category,
    String? city,
    bool? isVerified,
  }) {
    Query query = _vendors;

    if (category != null) {
      query = query.where('businessInfo.category', isEqualTo: category);
    }

    if (city != null) {
      query = query.where('contactInfo.address.city', isEqualTo: city);
    }

    if (isVerified != null) {
      query = query.where('verification.isVerified', isEqualTo: isVerified);
    }

    return query.snapshots();
  }

  Stream<QuerySnapshot> listenToPortfolioItems({
    String? vendorId,
    String? category,
    bool? isPublic,
  }) {
    Query query = _portfolio;

    if (vendorId != null) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }

    if (isPublic != null) {
      query = query.where('metadata.isPublic', isEqualTo: isPublic);
    }

    return query.snapshots();
  }

  Stream<QuerySnapshot> listenToEvents({
    String? vendorId,
    String? category,
    String? status,
  }) {
    Query query = _events;

    if (vendorId != null) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    return query.snapshots();
  }

  Stream<QuerySnapshot> listenToBookings({
    String? clientId,
    String? vendorId,
    String? status,
  }) {
    Query query = _bookings;

    if (clientId != null) {
      query = query.where('clientId', isEqualTo: clientId);
    }

    if (vendorId != null) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    return query.snapshots();
  }

  // Notification methods
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    await _notifications.add({
      'userId': userId,
      'title': title,
      'body': body,
      'data': data ?? {},
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<QuerySnapshot> getNotifications(String userId) async {
    return await _notifications
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _notifications.doc(notificationId).update({'isRead': true});
  }

  // Analytics methods
  Future<void> trackEvent({
    required String eventName,
    Map<String, dynamic>? parameters,
  }) async {
    // Implementation for analytics tracking
    // This would integrate with Firebase Analytics
  }

  Future<void> trackUserAction({
    required String action,
    Map<String, dynamic>? data,
  }) async {
    // Implementation for user action tracking
  }

  // Utility methods
  Future<bool> checkConnection() async {
    try {
      await _firestore.collection('test').limit(1).get();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> batchWrite(List<Map<String, dynamic>> operations) async {
    final batch = _firestore.batch();

    for (final operation in operations) {
      final type = operation['type'] as String;
      final collection = operation['collection'] as String;
      final docId = operation['docId'] as String?;
      final data = operation['data'] as Map<String, dynamic>?;

      switch (type) {
        case 'set':
          if (docId != null) {
            batch.set(_firestore.collection(collection).doc(docId), data!);
          } else {
            batch.set(_firestore.collection(collection).doc(), data!);
          }
          break;
        case 'update':
          batch.update(_firestore.collection(collection).doc(docId!), data!);
          break;
        case 'delete':
          batch.delete(_firestore.collection(collection).doc(docId!));
          break;
      }
    }

    await batch.commit();
  }
}
