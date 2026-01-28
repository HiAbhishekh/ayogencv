import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'api_service.dart';

/// Integration service for connecting vendor and client apps
class IntegrationService {
  static final IntegrationService _instance = IntegrationService._internal();
  factory IntegrationService() => _instance;
  IntegrationService._internal();

  final ApiService _apiService = ApiService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Real-time data synchronization
  Stream<QuerySnapshot> getVendorUpdates(String vendorId) {
    return _firestore.collection('vendors').doc(vendorId).snapshots().map((
      snapshot,
    ) {
      // Convert single document to QuerySnapshot for consistency
      return QuerySnapshot.fromMap({
        'documents': [snapshot.data()],
        'documentChanges': [],
        'metadata': const SnapshotMetadata(false, false),
      });
    });
  }

  Stream<QuerySnapshot> getPortfolioUpdates(String vendorId) {
    return _apiService.listenToPortfolioItems(vendorId: vendorId);
  }

  Stream<QuerySnapshot> getEventUpdates(String vendorId) {
    return _apiService.listenToEvents(vendorId: vendorId);
  }

  // Cross-app data sharing
  Future<Map<String, dynamic>> getVendorPublicData(String vendorId) async {
    final vendorDoc = await _apiService.getVendor(vendorId);
    final vendorData = vendorDoc.data() as Map<String, dynamic>?;

    if (vendorData == null) {
      throw Exception('Vendor not found');
    }

    // Return only public data that clients can see
    return {
      'id': vendorId,
      'businessInfo': {
        'name': vendorData['businessInfo']?['name'],
        'category': vendorData['businessInfo']?['category'],
        'description': vendorData['businessInfo']?['description'],
        'logo': vendorData['businessInfo']?['logo'],
        'website': vendorData['businessInfo']?['website'],
      },
      'contactInfo': {
        'phone': vendorData['contactInfo']?['phone'],
        'email': vendorData['contactInfo']?['email'],
        'address': vendorData['contactInfo']?['address'],
      },
      'verification': {
        'isVerified': vendorData['verification']?['isVerified'] ?? false,
      },
      'stats': {
        'averageRating': vendorData['stats']?['averageRating'] ?? 0.0,
        'totalReviews': vendorData['stats']?['totalReviews'] ?? 0,
        'totalBookings': vendorData['stats']?['totalBookings'] ?? 0,
      },
      'settings': {
        'isActive': vendorData['settings']?['isActive'] ?? true,
        'acceptingBookings':
            vendorData['settings']?['acceptingBookings'] ?? true,
      },
    };
  }

  Future<List<Map<String, dynamic>>> getVendorPortfolioForClients(
    String vendorId,
  ) async {
    final portfolioSnapshot = await _apiService.getPortfolioItems(
      vendorId: vendorId,
      isPublic: true,
    );

    return portfolioSnapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'title': data['title'],
        'description': data['description'],
        'category': data['category'],
        'tags': data['tags'] ?? [],
        'media': data['media'],
        'pricing': data['pricing'],
        'availability': data['availability'],
        'metadata': {
          'isPublic': data['metadata']?['isPublic'] ?? true,
          'isFeatured': data['metadata']?['isFeatured'] ?? false,
          'viewCount': data['metadata']?['viewCount'] ?? 0,
          'likeCount': data['metadata']?['likeCount'] ?? 0,
        },
        'createdAt': data['createdAt'],
        'updatedAt': data['updatedAt'],
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getVendorEventsForClients(
    String vendorId,
  ) async {
    final eventsSnapshot = await _apiService.getEvents(
      vendorId: vendorId,
      status: 'published',
    );

    return eventsSnapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'title': data['title'],
        'description': data['description'],
        'category': data['category'],
        'eventType': data['eventType'],
        'pricing': data['pricing'],
        'schedule': data['schedule'],
        'location': data['location'],
        'capacity': data['capacity'],
        'requirements': data['requirements'],
        'status': data['status'],
        'createdAt': data['createdAt'],
        'updatedAt': data['updatedAt'],
      };
    }).toList();
  }

  // Booking integration
  Future<String> createBookingFromClient({
    required String clientId,
    required String vendorId,
    required Map<String, dynamic> bookingData,
  }) async {
    // Validate vendor exists and is accepting bookings
    final vendorDoc = await _apiService.getVendor(vendorId);
    final vendorData = vendorDoc.data() as Map<String, dynamic>?;

    if (vendorData == null) {
      throw Exception('Vendor not found');
    }

    if (vendorData['settings']?['acceptingBookings'] != true) {
      throw Exception('Vendor is not accepting bookings');
    }

    // Create booking
    final bookingId = await _apiService.createBooking({
      'clientId': clientId,
      'vendorId': vendorId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      ...bookingData,
    });

    // Notify vendor
    await _apiService.sendNotification(
      userId: vendorId,
      title: 'New Booking Request',
      body: 'You have received a new booking request',
      data: {
        'type': 'booking_request',
        'bookingId': bookingId,
        'clientId': clientId,
      },
    );

    return bookingId;
  }

  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
    String? vendorId,
    String? clientId,
  }) async {
    await _apiService.updateBooking(bookingId, {
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Notify the other party
    final bookingDoc = await _apiService.getBooking(bookingId);
    final bookingData = bookingDoc.data() as Map<String, dynamic>?;

    if (bookingData != null) {
      final targetUserId = vendorId ?? bookingData['clientId'];
      final otherUserId = clientId ?? bookingData['vendorId'];

      await _apiService.sendNotification(
        userId: otherUserId,
        title: 'Booking Status Updated',
        body: 'Your booking status has been updated to $status',
        data: {
          'type': 'booking_update',
          'bookingId': bookingId,
          'status': status,
        },
      );
    }
  }

  // Review integration
  Future<String> createReviewFromClient({
    required String clientId,
    required String vendorId,
    required String bookingId,
    required Map<String, dynamic> reviewData,
  }) async {
    // Validate booking exists and is completed
    final bookingDoc = await _apiService.getBooking(bookingId);
    final bookingData = bookingDoc.data() as Map<String, dynamic>?;

    if (bookingData == null) {
      throw Exception('Booking not found');
    }

    if (bookingData['status'] != 'completed') {
      throw Exception('Can only review completed bookings');
    }

    // Create review
    final reviewId = await _apiService.createReview({
      'clientId': clientId,
      'vendorId': vendorId,
      'bookingId': bookingId,
      'isVerified': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      ...reviewData,
    });

    // Update vendor stats
    await _updateVendorStats(vendorId);

    // Notify vendor
    await _apiService.sendNotification(
      userId: vendorId,
      title: 'New Review Received',
      body: 'You have received a new review',
      data: {'type': 'new_review', 'reviewId': reviewId, 'clientId': clientId},
    );

    return reviewId;
  }

  // Quotation integration
  Future<String> createQuotationRequest({
    required String clientId,
    required String vendorId,
    required Map<String, dynamic> requestData,
  }) async {
    // Validate vendor exists
    final vendorDoc = await _apiService.getVendor(vendorId);
    if (!vendorDoc.exists) {
      throw Exception('Vendor not found');
    }

    // Create quotation request
    final quotationId = await _apiService.createQuotation({
      'clientId': clientId,
      'vendorId': vendorId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      ...requestData,
    });

    // Notify vendor
    await _apiService.sendNotification(
      userId: vendorId,
      title: 'New Quotation Request',
      body: 'You have received a new quotation request',
      data: {
        'type': 'quotation_request',
        'quotationId': quotationId,
        'clientId': clientId,
      },
    );

    return quotationId;
  }

  Future<void> respondToQuotation({
    required String quotationId,
    required Map<String, dynamic> responseData,
  }) async {
    await _apiService.updateQuotation(quotationId, {
      'response': responseData,
      'status': 'responded',
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Notify client
    final quotationDoc = await _apiService.getQuotation(quotationId);
    final quotationData = quotationDoc.data() as Map<String, dynamic>?;

    if (quotationData != null) {
      await _apiService.sendNotification(
        userId: quotationData['clientId'],
        title: 'Quotation Response Received',
        body: 'You have received a response to your quotation request',
        data: {'type': 'quotation_response', 'quotationId': quotationId},
      );
    }
  }

  // Search integration
  Future<List<Map<String, dynamic>>> searchVendorsForClients({
    String? query,
    String? category,
    String? city,
    bool? isVerified,
    int? limit,
  }) async {
    QuerySnapshot snapshot;

    if (query != null && query.isNotEmpty) {
      snapshot = await _apiService.searchVendors(query);
    } else {
      snapshot = await _apiService.getVendors(
        category: category,
        city: city,
        isVerified: isVerified,
        limit: limit,
      );
    }

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'businessInfo': data['businessInfo'],
        'contactInfo': data['contactInfo'],
        'verification': data['verification'],
        'stats': data['stats'],
        'settings': data['settings'],
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> searchPortfolioForClients({
    String? query,
    String? category,
    String? vendorId,
    int? limit,
  }) async {
    QuerySnapshot snapshot;

    if (query != null && query.isNotEmpty) {
      snapshot = await _apiService.searchPortfolioItems(query);
    } else {
      snapshot = await _apiService.getPortfolioItems(
        vendorId: vendorId,
        category: category,
        isPublic: true,
        limit: limit,
      );
    }

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'vendorId': data['vendorId'],
        'title': data['title'],
        'description': data['description'],
        'category': data['category'],
        'tags': data['tags'] ?? [],
        'media': data['media'],
        'pricing': data['pricing'],
        'availability': data['availability'],
        'metadata': data['metadata'],
        'createdAt': data['createdAt'],
        'updatedAt': data['updatedAt'],
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> searchEventsForClients({
    String? query,
    String? category,
    String? city,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    QuerySnapshot snapshot;

    if (query != null && query.isNotEmpty) {
      snapshot = await _apiService.searchEvents(query);
    } else {
      snapshot = await _apiService.getEvents(
        category: category,
        status: 'published',
        startDate: startDate,
        endDate: endDate,
        limit: limit,
      );
    }

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'vendorId': data['vendorId'],
        'title': data['title'],
        'description': data['description'],
        'category': data['category'],
        'eventType': data['eventType'],
        'pricing': data['pricing'],
        'schedule': data['schedule'],
        'location': data['location'],
        'capacity': data['capacity'],
        'requirements': data['requirements'],
        'status': data['status'],
        'createdAt': data['createdAt'],
        'updatedAt': data['updatedAt'],
      };
    }).toList();
  }

  // Analytics integration
  Future<Map<String, dynamic>> getVendorAnalytics(String vendorId) async {
    final portfolioSnapshot = await _apiService.getPortfolioItems(
      vendorId: vendorId,
    );
    final eventsSnapshot = await _apiService.getEvents(vendorId: vendorId);
    final bookingsSnapshot = await _apiService.getBookings(vendorId: vendorId);
    final reviewsSnapshot = await _apiService.getReviews(vendorId: vendorId);

    return {
      'portfolio': {
        'totalItems': portfolioSnapshot.docs.length,
        'publicItems': portfolioSnapshot.docs
            .where((doc) => doc.data()['metadata']?['isPublic'] == true)
            .length,
        'featuredItems': portfolioSnapshot.docs
            .where((doc) => doc.data()['metadata']?['isFeatured'] == true)
            .length,
      },
      'events': {
        'totalEvents': eventsSnapshot.docs.length,
        'publishedEvents': eventsSnapshot.docs
            .where((doc) => doc.data()['status'] == 'published')
            .length,
        'upcomingEvents': eventsSnapshot.docs.where((doc) {
          final startDate = doc.data()['schedule']?['startDate'] as Timestamp?;
          return startDate != null &&
              startDate.toDate().isAfter(DateTime.now());
        }).length,
      },
      'bookings': {
        'totalBookings': bookingsSnapshot.docs.length,
        'pendingBookings': bookingsSnapshot.docs
            .where((doc) => doc.data()['status'] == 'pending')
            .length,
        'confirmedBookings': bookingsSnapshot.docs
            .where((doc) => doc.data()['status'] == 'confirmed')
            .length,
        'completedBookings': bookingsSnapshot.docs
            .where((doc) => doc.data()['status'] == 'completed')
            .length,
      },
      'reviews': {
        'totalReviews': reviewsSnapshot.docs.length,
        'averageRating': reviewsSnapshot.docs.isNotEmpty
            ? reviewsSnapshot.docs
                      .map((doc) => doc.data()['rating'] as num)
                      .reduce((a, b) => a + b) /
                  reviewsSnapshot.docs.length
            : 0.0,
        'verifiedReviews': reviewsSnapshot.docs
            .where((doc) => doc.data()['isVerified'] == true)
            .length,
      },
    };
  }

  // Helper methods
  Future<void> _updateVendorStats(String vendorId) async {
    final reviewsSnapshot = await _apiService.getReviews(vendorId: vendorId);
    final bookingsSnapshot = await _apiService.getBookings(vendorId: vendorId);

    final totalReviews = reviewsSnapshot.docs.length;
    final averageRating = totalReviews > 0
        ? reviewsSnapshot.docs
                  .map((doc) => doc.data()['rating'] as num)
                  .reduce((a, b) => a + b) /
              totalReviews
        : 0.0;

    final totalBookings = bookingsSnapshot.docs.length;
    final completedBookings = bookingsSnapshot.docs
        .where((doc) => doc.data()['status'] == 'completed')
        .length;

    await _apiService.updateVendor(vendorId, {
      'stats': {
        'totalReviews': totalReviews,
        'averageRating': averageRating,
        'totalBookings': totalBookings,
        'completedBookings': completedBookings,
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Real-time synchronization
  Stream<Map<String, dynamic>> getRealTimeVendorData(String vendorId) {
    return _firestore
        .collection('vendors')
        .doc(vendorId)
        .snapshots()
        .map((snapshot) => snapshot.data() as Map<String, dynamic>);
  }

  Stream<List<Map<String, dynamic>>> getRealTimePortfolioData(String vendorId) {
    return _firestore
        .collection('portfolio')
        .where('vendorId', isEqualTo: vendorId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<Map<String, dynamic>>> getRealTimeEventData(String vendorId) {
    return _firestore
        .collection('events')
        .where('vendorId', isEqualTo: vendorId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
