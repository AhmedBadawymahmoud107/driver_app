// lib/app/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import '../models/LoadModel.dart';
import '../models/driver_model.dart';
import '../models/vehicle_model.dart';
import '../models/DriverActivityModel.dart';

class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  static const String usersCollection = 'users';
  static const String loadsCollection = 'loads';
  static const String bidsCollection = 'bids';
  static const String trackingCollection = 'tracking';
  static const String paymentsCollection = 'payments';
  static const String notificationsCollection = 'notifications';
  static const String ratingsCollection = 'ratings';
  static const String driversCollection = 'drivers';
  static const String vehiclesCollection = 'vehicles';
  static const String activitiesCollection = 'activities';
  static const String documentsCollection = 'documents';

  static String? get currentDriverId => _auth.currentUser?.uid;

  static Future<void> initialize() async {
    try {
      _firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      print('FirestoreService: Initialized successfully');
    } catch (e) {
      print('FirestoreService: Error initializing: $e');
    }
  }

  static Future<bool> isConnected() async {
    try {
      await _firestore.enableNetwork();
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<DriverModel?> getDriverProfile(String firebaseUid) async {
    try {
      final querySnapshot = await _firestore
          .collection(driversCollection)
          .where('firebase_uid', isEqualTo: firebaseUid)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final docData = querySnapshot.docs.first.data();
        final processedData = _processDriverData(docData);
        return DriverModel.fromMap(processedData);
      }
      return null;
    } catch (e) {
      print('FirestoreService: Error getting driver profile: $e');
      return null;
    }
  }

  static Map<String, dynamic> _processDriverData(Map<String, dynamic> rawData) {
    final processedData = Map<String, dynamic>.from(rawData);

    final timestampToStringFields = [
      'created_at',
      'updated_at',
      'sync_updated_at',
      'last_active',
      'verified_at',
      'last_vehicle_added_at',
      'vehicle_count_updated_at',
      'vehicle_sync_at',
      'date_of_birth',
      'join_date',
      'license_expiry',
    ];

    for (final field in timestampToStringFields) {
      if (processedData[field] is Timestamp) {
        final timestamp = processedData[field] as Timestamp;
        processedData[field] = timestamp.toDate().toIso8601String();
      }
    }

    final stringFields = [
      'firebase_uid',
      'name',
      'email',
      'phone',
      'address',
      'availability_status',
      'city',
      'country',
      'gender',
      'issuing_state',
      'last_modified_by',
      'license_class',
      'license_number',
      'license_type',
      'location_address',
      'postal_code',
      'rating',
      'state',
      'status',
      'total_earnings',
      'verification_status',
      'last_vehicle_added',
    ];

    for (final field in stringFields) {
      if (processedData[field] != null && processedData[field] is! String) {
        processedData[field] = processedData[field].toString();
      }
    }

    final doubleFields = [
      'cancellation_rate',
      'completion_rate',
      'latitude',
      'longitude',
    ];
    for (final field in doubleFields) {
      if (processedData[field] != null) {
        if (processedData[field] is String) {
          try {
            processedData[field] = double.parse(processedData[field]);
          } catch (e) {
            processedData[field] = 0.0;
          }
        } else if (processedData[field] is int) {
          processedData[field] = processedData[field].toDouble();
        }
      }
    }

    final intFields = [
      'cancelled_rides',
      'completed_rides',
      'total_rides',
      'total_vehicles',
    ];
    for (final field in intFields) {
      if (processedData[field] != null) {
        if (processedData[field] is String) {
          try {
            processedData[field] = int.parse(processedData[field]);
          } catch (e) {
            processedData[field] = 0;
          }
        } else if (processedData[field] is double) {
          processedData[field] = processedData[field].toInt();
        }
      }
    }

    if (processedData['vehicle_ids'] != null) {
      if (processedData['vehicle_ids'] is! List) {
        processedData['vehicle_ids'] = [];
      } else {
        final List<dynamic> originalList = processedData['vehicle_ids'];
        processedData['vehicle_ids'] = originalList
            .map((item) => item.toString())
            .toList();
      }
    }

    return processedData;
  }

  static Future<bool> createDriverProfile(DriverModel driver) async {
    try {
      final docRef = _firestore.collection(driversCollection).doc();
      final driverData = driver.toMap();
      driverData['created_at'] = FieldValue.serverTimestamp();
      driverData['updated_at'] = FieldValue.serverTimestamp();
      driverData['sync_updated_at'] = FieldValue.serverTimestamp();
      await docRef.set(driverData);
      return true;
    } catch (e) {
      print('FirestoreService: Error creating driver profile: $e');
      return false;
    }
  }

  static Future<bool> updateDriverProfile(DriverModel driver) async {
    try {
      final querySnapshot = await _firestore
          .collection(driversCollection)
          .where('firebase_uid', isEqualTo: driver.firebaseUid)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs.first.id;
        final driverData = driver.toMap();
        driverData['updated_at'] = FieldValue.serverTimestamp();
        driverData['sync_updated_at'] = FieldValue.serverTimestamp();
        await _firestore
            .collection(driversCollection)
            .doc(docId)
            .update(driverData);
        return true;
      }
      return false;
    } catch (e) {
      print('FirestoreService: Error updating driver profile: $e');
      return false;
    }
  }

  static Future<bool> updateDriverLocation(
    double latitude,
    double longitude, {
    String? address,
  }) async {
    try {
      final driverId = currentDriverId;
      if (driverId == null) return false;

      final querySnapshot = await _firestore
          .collection(driversCollection)
          .where('firebase_uid', isEqualTo: driverId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs.first.id;
        final updateData = {
          'latitude': latitude,
          'longitude': longitude,
          'last_active': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        };

        if (address != null) updateData['location_address'] = address;
        await _firestore
            .collection(driversCollection)
            .doc(docId)
            .update(updateData);
        return true;
      }
      return false;
    } catch (e) {
      print('FirestoreService: Error updating driver location: $e');
      return false;
    }
  }

  static Future<bool> updateDriverAvailability(
    DriverAvailabilityStatus status,
  ) async {
    try {
      final driverId = currentDriverId;
      if (driverId == null) return false;

      final querySnapshot = await _firestore
          .collection(driversCollection)
          .where('firebase_uid', isEqualTo: driverId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs.first.id;
        await _firestore.collection(driversCollection).doc(docId).update({
          'availability_status': status.value,
          'last_active': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        });

        await logDriverActivity(
          driverId,
          ActivityType.statusChange,
          'Changed availability to ${status.value}',
          metadata: {'new_status': status.value},
        );
        return true;
      }
      return false;
    } catch (e) {
      print('FirestoreService: Error updating driver availability: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>> getDriverStatistics(
    String firebaseUid,
  ) async {
    try {
      final driver = await getDriverProfile(firebaseUid);
      if (driver == null) return {};

      final bidsSnapshot = await _firestore
          .collection(bidsCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .get();

      final acceptedBidsSnapshot = await _firestore
          .collection(bidsCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .where('status', isEqualTo: BidStatus.accepted.name)
          .get();

      final pendingBidsSnapshot = await _firestore
          .collection(bidsCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .where('status', isEqualTo: BidStatus.pending.name)
          .get();

      final completedShipmentsSnapshot = await _firestore
          .collection(loadsCollection)
          .where('assignedDriverId', isEqualTo: firebaseUid)
          .where('status', isEqualTo: LoadStatus.completed.name)
          .get();

      final activeShipmentsSnapshot = await _firestore
          .collection(loadsCollection)
          .where('assignedDriverId', isEqualTo: firebaseUid)
          .where(
            'status',
            whereIn: [
              LoadStatus.assigned.name,
              LoadStatus.pickup.name,
              LoadStatus.inProgress.name,
            ],
          )
          .get();

      return {
        'totalEarnings': double.tryParse(driver.totalEarnings) ?? 0.0,
        'totalTrips': driver.totalRides,
        'completedTrips': driver.completedRides,
        'cancelledTrips': driver.cancelledRides,
        'rating': double.tryParse(driver.rating) ?? 0.0,
        'totalBids': bidsSnapshot.size,
        'acceptedBids': acceptedBidsSnapshot.size,
        'pendingBids': pendingBidsSnapshot.size,
        'completedShipments': completedShipmentsSnapshot.size,
        'activeShipments': activeShipmentsSnapshot.size,
        'successRate': bidsSnapshot.size > 0
            ? (acceptedBidsSnapshot.size / bidsSnapshot.size) * 100
            : 0.0,
        'completionRate': driver.completionRate,
        'cancellationRate': driver.cancellationRate,
      };
    } catch (e) {
      print('FirestoreService: Error getting driver statistics: $e');
      return {};
    }
  }

  static Future<List<VehicleModel>> getDriverVehicles(
    String firebaseUid,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(vehiclesCollection)
          .where('driver_id', isEqualTo: firebaseUid)
          .orderBy('created_at', descending: false)
          .get();

      final vehicles = snapshot.docs
          .map((doc) {
            try {
              return VehicleModel.fromMap({...doc.data(), 'id': doc.id});
            } catch (e) {
              print('Error parsing vehicle ${doc.id}: $e');
              return null;
            }
          })
          .where((vehicle) => vehicle != null)
          .cast<VehicleModel>()
          .toList();

      return vehicles;
    } catch (e) {
      print('FirestoreService: Error getting driver vehicles: $e');
      return [];
    }
  }

  static Future<String?> addVehicle(VehicleModel vehicle) async {
    try {
      final vehicleData = vehicle.toMap();
      vehicleData.remove('id');
      vehicleData['created_at'] = FieldValue.serverTimestamp();
      vehicleData['updated_at'] = FieldValue.serverTimestamp();

      final docRef = await _firestore
          .collection(vehiclesCollection)
          .add(vehicleData);
      await docRef.update({'id': docRef.id});
      await _linkVehicleToDriver(
        vehicle.driverId,
        docRef.id,
        vehicle.vehicleNumber,
      );
      await _updateDriverVehicleCount(vehicle.driverId);
      return docRef.id;
    } catch (e) {
      print('FirestoreService: Error adding vehicle: $e');
      return null;
    }
  }

  static Future<bool> _linkVehicleToDriver(
    String driverId,
    String vehicleId,
    String vehicleNumber,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(driversCollection)
          .where('firebase_uid', isEqualTo: driverId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final driverDocId = querySnapshot.docs.first.id;
        final driverData = querySnapshot.docs.first.data();

        List<String> currentVehicleIds = [];
        if (driverData['vehicle_ids'] != null) {
          currentVehicleIds = List<String>.from(driverData['vehicle_ids']);
        }

        if (!currentVehicleIds.contains(vehicleId)) {
          currentVehicleIds.add(vehicleId);
          await _firestore
              .collection(driversCollection)
              .doc(driverDocId)
              .update({
                'vehicle_ids': currentVehicleIds,
                'total_vehicles': currentVehicleIds.length,
                'updated_at': FieldValue.serverTimestamp(),
                'last_vehicle_added': vehicleNumber,
                'last_vehicle_added_at': FieldValue.serverTimestamp(),
              });
        }
        return true;
      }
      return false;
    } catch (e) {
      print('FirestoreService: Error linking vehicle to driver: $e');
      return false;
    }
  }

  static Future<void> _updateDriverVehicleCount(String driverId) async {
    try {
      final vehiclesSnapshot = await _firestore
          .collection(vehiclesCollection)
          .where('driver_id', isEqualTo: driverId)
          .where('is_active', isEqualTo: true)
          .get();

      final vehicleCount = vehiclesSnapshot.size;
      final driverQuery = await _firestore
          .collection(driversCollection)
          .where('firebase_uid', isEqualTo: driverId)
          .limit(1)
          .get();

      if (driverQuery.docs.isNotEmpty) {
        await driverQuery.docs.first.reference.update({
          'total_vehicles': vehicleCount,
          'vehicle_count_updated_at': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('FirestoreService: Error updating driver vehicle count: $e');
    }
  }

  static Future<bool> updateVehicle(VehicleModel vehicle) async {
    try {
      final vehicleData = vehicle.toMap();
      vehicleData.remove('id');
      vehicleData['updated_at'] = FieldValue.serverTimestamp();
      await _firestore
          .collection(vehiclesCollection)
          .doc(vehicle.id)
          .update(vehicleData);
      return true;
    } catch (e) {
      print('FirestoreService: Error updating vehicle: $e');
      return false;
    }
  }

  static Future<bool> deleteVehicle(String vehicleId) async {
    try {
      await _firestore.collection(vehiclesCollection).doc(vehicleId).delete();
      return true;
    } catch (e) {
      print('FirestoreService: Error deleting vehicle: $e');
      return false;
    }
  }

  static Stream<List<LoadModel>> streamNearbyLoads({
    required double driverLat,
    required double driverLng,
    double radiusKm = 50.0,
    int limit = 30,
  }) {
    return _firestore
        .collection(loadsCollection)
        .where(
          'status',
          whereIn: [LoadStatus.posted.name, LoadStatus.bidding.name],
        )
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit * 2)
        .snapshots()
        .map((snapshot) {
          final loads = snapshot.docs
              .map(
                (doc) => LoadModel.fromMap({
                  ...doc.data() as Map<String, dynamic>,
                  'id': doc.id,
                }),
              )
              .toList();

          return loads
              .where((load) {
                if (load.pickupCoordinates == null) return false;
                final pickupLat = load.pickupCoordinates!['lat'] ?? 0.0;
                final pickupLng = load.pickupCoordinates!['lng'] ?? 0.0;
                final distance = _calculateDistance(
                  driverLat,
                  driverLng,
                  pickupLat,
                  pickupLng,
                );
                return distance <= radiusKm;
              })
              .take(limit)
              .toList();
        });
  }
  // lib/services/firestore_service.dart - استبدل streamAvailableLoads

  static Stream<List<LoadModel>> streamAvailableLoads({
    VehicleType? vehicleType,
    String? location,
    double? maxDistance,
    int limit = 50,
  }) {
    Query query = _firestore
        .collection(loadsCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true);

    return query.limit(limit).snapshots().map((snapshot) {
      final loads = <LoadModel>[];
      print('📥 Snapshot has ${snapshot.docs.length} docs');

      for (final doc in snapshot.docs) {
        try {
          final data = {...doc.data() as Map<String, dynamic>, 'id': doc.id};
          print('📄 Doc status: ${data['status']}');

          final load = LoadModel.fromMap(data);
          print('✅ Parsed: ${load.title} - status=${load.status}');
          loads.add(load);
        } catch (e) {
          print('❌ Error parsing ${doc.id}: $e');
        }
      }

      print('📊 Total loaded: ${loads.length}');
      return loads;
    });
  }

  static Stream<List<LoadModel>> streamUrgentLoads({int limit = 20}) {
    return _firestore
        .collection(loadsCollection)
        .where(
          'status',
          whereIn: [LoadStatus.posted.name, LoadStatus.bidding.name],
        )
        .where('isActive', isEqualTo: true)
        .where('isUrgent', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(
                (doc) => LoadModel.fromMap({
                  ...doc.data() as Map<String, dynamic>,
                  'id': doc.id,
                }),
              )
              .toList();
        });
  }

  static Future<LoadModel?> getLoad(String loadId) async {
    try {
      final doc = await _firestore
          .collection(loadsCollection)
          .doc(loadId)
          .get();
      if (doc.exists && doc.data() != null) {
        return LoadModel.fromMap({...doc.data()!, 'id': doc.id});
      }
      return null;
    } catch (e) {
      print('FirestoreService: Error getting load: $e');
      return null;
    }
  }

  static Future<List<LoadModel>> searchLoads({
    String? query,
    VehicleType? vehicleType,
    String? location,
    double? minBudget,
    double? maxBudget,
    bool urgentOnly = false,
    int limit = 30,
  }) async {
    try {
      Query baseQuery = _firestore
          .collection(loadsCollection)
          .where(
            'status',
            whereIn: [LoadStatus.posted.name, LoadStatus.bidding.name],
          )
          .where('isActive', isEqualTo: true);

      if (vehicleType != null) {
        baseQuery = baseQuery.where('vehicleType', isEqualTo: vehicleType.name);
      }
      if (location != null && location.isNotEmpty) {
        baseQuery = baseQuery
            .where('pickupLocation', isGreaterThanOrEqualTo: location)
            .where('pickupLocation', isLessThan: location + '\uf8ff');
      }
      if (minBudget != null) {
        baseQuery = baseQuery.where(
          'budget',
          isGreaterThanOrEqualTo: minBudget,
        );
      }
      if (maxBudget != null) {
        baseQuery = baseQuery.where('budget', isLessThanOrEqualTo: maxBudget);
      }
      if (urgentOnly) {
        baseQuery = baseQuery.where('isUrgent', isEqualTo: true);
      }

      final snapshot = await baseQuery
          .orderBy('createdAt', descending: true)
          .limit(limit * 2)
          .get();

      List<LoadModel> loads = snapshot.docs
          .map(
            (doc) => LoadModel.fromMap({
              ...doc.data() as Map<String, dynamic>,
              'id': doc.id,
            }),
          )
          .toList();

      if (query != null && query.trim().isNotEmpty) {
        final queryLower = query.toLowerCase();
        loads = loads
            .where(
              (load) =>
                  load.title.toLowerCase().contains(queryLower) ||
                  load.pickupLocation.toLowerCase().contains(queryLower) ||
                  load.deliveryLocation.toLowerCase().contains(queryLower) ||
                  (load.description?.toLowerCase().contains(queryLower) ??
                      false),
            )
            .toList();
      }

      return loads.take(limit).toList();
    } catch (e) {
      print('FirestoreService: Error searching loads: $e');
      return [];
    }
  }

  static Future<String?> submitBid({
    required String loadId,
    required double bidAmount,
    required DateTime estimatedPickup,
    required DateTime estimatedDelivery,
    String? notes,
    String? vehicleType,
    String? vehicleNumber,
  }) async {
    try {
      final driverId = currentDriverId;
      if (driverId == null) throw Exception('Driver not authenticated');

      final existingBidQuery = await _firestore
          .collection(bidsCollection)
          .where('driverId', isEqualTo: driverId)
          .where('loadId', isEqualTo: loadId)
          .where('status', isEqualTo: BidStatus.pending.name)
          .limit(1)
          .get();

      if (existingBidQuery.docs.isNotEmpty) {
        throw Exception('You already have a pending bid for this load');
      }

      final driverProfile = await getDriverProfile(driverId);
      if (driverProfile == null) throw Exception('Driver profile not found');

      final bid = BidModel(
        id: '',
        loadId: loadId,
        driverId: driverId,
        driverName: driverProfile.name,
        bidAmount: bidAmount,
        vehicleType: vehicleType ?? 'truck',
        vehicleNumber: vehicleNumber ?? '',
        estimatedPickup: estimatedPickup,
        estimatedDelivery: estimatedDelivery,
        status: BidStatus.pending,
        notes: notes,
        createdAt: DateTime.now(),
        driverRating: double.tryParse(driverProfile.rating) ?? 0.0,
        completedTrips: driverProfile.completedRides,
      );

      final bidData = bid.toMap();
      bidData.remove('id');
      bidData['createdAt'] = FieldValue.serverTimestamp();
      bidData['estimatedPickup'] = Timestamp.fromDate(estimatedPickup);
      bidData['estimatedDelivery'] = Timestamp.fromDate(estimatedDelivery);

      final docRef = await _firestore.collection(bidsCollection).add(bidData);
      await docRef.update({'id': docRef.id});

      await logDriverActivity(
        driverId,
        ActivityType.bidSubmission,
        'Submitted bid for load: $loadId',
        metadata: {
          'load_id': loadId,
          'bid_amount': bidAmount,
          'bid_id': docRef.id,
        },
      );

      return docRef.id;
    } catch (e) {
      print('FirestoreService: Error in submitBid: $e');
      return null;
    }
  }

  static Stream<List<BidModel>> streamDriverBids({int limit = 50}) {
    final driverId = currentDriverId;
    if (driverId == null) return Stream.value([]);

    return _firestore
        .collection(bidsCollection)
        .where('driverId', isEqualTo: driverId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => BidModel.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
        });
  }

  static Stream<List<BidModel>> streamPendingBids() {
    final driverId = currentDriverId;
    if (driverId == null) return Stream.value([]);

    return _firestore
        .collection(bidsCollection)
        .where('driverId', isEqualTo: driverId)
        .where('status', isEqualTo: BidStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => BidModel.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
        });
  }

  static Stream<List<BidModel>> streamAcceptedBids() {
    final driverId = currentDriverId;
    if (driverId == null) return Stream.value([]);

    return _firestore
        .collection(bidsCollection)
        .where('driverId', isEqualTo: driverId)
        .where('status', isEqualTo: BidStatus.accepted.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => BidModel.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
        });
  }

  static Future<bool> withdrawBid(String bidId) async {
    try {
      await _firestore.collection(bidsCollection).doc(bidId).update({
        'status': BidStatus.cancelled.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final driverId = currentDriverId;
      if (driverId != null) {
        await logDriverActivity(
          driverId,
          ActivityType.bidWithdrawal,
          'Withdrew bid: $bidId',
          metadata: {'bid_id': bidId},
        );
      }
      return true;
    } catch (e) {
      print('FirestoreService: Error withdrawing bid: $e');
      return false;
    }
  }

  static Stream<List<LoadModel>> streamDriverShipments() {
    final driverId = currentDriverId;
    if (driverId == null) return Stream.value([]);

    return _firestore
        .collection(loadsCollection)
        .where('assignedDriverId', isEqualTo: driverId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = {...doc.data() as Map<String, dynamic>, 'id': doc.id};
            return LoadModel.fromMap(data);
          }).toList();
        });
  }

  static Stream<LoadModel?> streamShipment(String shipmentId) {
    return _firestore
        .collection(loadsCollection)
        .doc(shipmentId)
        .snapshots()
        .map((doc) {
          if (doc.exists && doc.data() != null) {
            return LoadModel.fromMap({...doc.data()!, 'id': doc.id});
          }
          return null;
        });
  }

  static Future<bool> logDriverActivity(
    String driverId,
    ActivityType type,
    String description, {
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final activity = ActivityModel(
        id: '',
        driverId: driverId,
        type: type,
        description: description,
        timestamp: DateTime.now(),
        metadata: metadata,
      );

      final activityData = activity.toMap();
      activityData.remove('id');
      activityData['timestamp'] = FieldValue.serverTimestamp();
      await _firestore.collection(activitiesCollection).add(activityData);
      return true;
    } catch (e) {
      print('FirestoreService: Error logging driver activity: $e');
      return false;
    }
  }

  static Stream<List<ActivityModel>> streamDriverActivities(
    String driverId, {
    int limit = 30,
  }) {
    return _firestore
        .collection(activitiesCollection)
        .where('driverId', isEqualTo: driverId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(
                (doc) => ActivityModel.fromMap({...doc.data(), 'id': doc.id}),
              )
              .toList();
        });
  }

  static Stream<List<Map<String, dynamic>>> streamDriverNotifications({
    int limit = 20,
  }) {
    final driverId = currentDriverId;
    if (driverId == null) return Stream.value([]);

    return _firestore
        .collection(notificationsCollection)
        .where('userId', isEqualTo: driverId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList();
        });
  }

  static Future<bool> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore
          .collection(notificationsCollection)
          .doc(notificationId)
          .update({'isRead': true, 'updatedAt': FieldValue.serverTimestamp()});
      return true;
    } catch (e) {
      print('FirestoreService: Error marking notification as read: $e');
      return false;
    }
  }

  static Stream<DriverModel?> driverProfileStream(String firebaseUid) {
    return _firestore
        .collection(driversCollection)
        .where('firebase_uid', isEqualTo: firebaseUid)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            final processedData = _processDriverData(
              snapshot.docs.first.data(),
            );
            return DriverModel.fromMap(processedData);
          }
          return null;
        });
  }

  static Stream<List<VehicleModel>> driverVehiclesStream(String firebaseUid) {
    return _firestore
        .collection(vehiclesCollection)
        .where('driver_id', isEqualTo: firebaseUid)
        .orderBy('created_at', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => VehicleModel.fromMap({...doc.data(), 'id': doc.id}))
              .toList(),
        );
  }

  static Future<bool> updateDriverStatus(
    String firebaseUid,
    DriverAvailabilityStatus status,
  ) async {
    return await updateDriverAvailability(status);
  }

  static Future<List<BidModel>> getDriverBids(
    String firebaseUid, {
    int limit = 50,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(bidsCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => BidModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      print('FirestoreService: Error getting driver bids: $e');
      return [];
    }
  }

  static Stream<List<BidModel>> driverBidsStream(String firebaseUid) {
    return streamDriverBids();
  }

  static Future<bool> updateBidStatus(String bidId, BidStatus status) async {
    try {
      await _firestore.collection(bidsCollection).doc(bidId).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('FirestoreService: Error updating bid status: $e');
      return false;
    }
  }

  static Future<bool> deleteDriverAccount(String firebaseUid) async {
    try {
      final batch = _firestore.batch();

      final driverQuery = await _firestore
          .collection(driversCollection)
          .where('firebase_uid', isEqualTo: firebaseUid)
          .limit(1)
          .get();
      if (driverQuery.docs.isNotEmpty) {
        batch.delete(driverQuery.docs.first.reference);
      }

      final vehiclesQuery = await _firestore
          .collection(vehiclesCollection)
          .where('driver_id', isEqualTo: firebaseUid)
          .get();
      for (final doc in vehiclesQuery.docs) {
        batch.delete(doc.reference);
      }

      final activitiesQuery = await _firestore
          .collection(activitiesCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .get();
      for (final doc in activitiesQuery.docs) {
        batch.delete(doc.reference);
      }

      final bidsQuery = await _firestore
          .collection(bidsCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .get();
      for (final doc in bidsQuery.docs) {
        batch.delete(doc.reference);
      }

      final documentsQuery = await _firestore
          .collection(documentsCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .get();
      for (final doc in documentsQuery.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      return true;
    } catch (e) {
      print('FirestoreService: Error deleting driver account: $e');
      return false;
    }
  }

  static Future<bool> updateLoadStatus(String loadId, LoadStatus status) async {
    try {
      await _firestore.collection(loadsCollection).doc(loadId).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('FirestoreService: Error updating load status: $e');
      return false;
    }
  }

  static Future<bool> updateDriverStatistics(
    String firebaseUid,
    Map<String, dynamic> stats,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(driversCollection)
          .where('firebase_uid', isEqualTo: firebaseUid)
          .limit(1)
          .get();
      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs.first.id;
        await _firestore.collection(driversCollection).doc(docId).update({
          ...stats,
          'updated_at': FieldValue.serverTimestamp(),
        });
        return true;
      }
      return false;
    } catch (e) {
      print('FirestoreService: Error updating driver statistics: $e');
      return false;
    }
  }

  static Future<List<ActivityModel>> getDriverActivities(
    String firebaseUid, {
    int limit = 50,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(activitiesCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ActivityModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      print('FirestoreService: Error getting driver activities: $e');
      return [];
    }
  }

  static Map<String, String> validateDriverData(DriverModel driver) {
    final errors = <String, String>{};
    if (driver.name.trim().isEmpty) {
      errors['name'] = 'Name is required';
    }
    if (driver.email.trim().isEmpty) {
      errors['email'] = 'Email is required';
    } else if (!RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(driver.email)) {
      errors['email'] = 'Invalid email format';
    }
    if (driver.phone.trim().isEmpty) {
      errors['phone'] = 'Phone number is required';
    }
    if (driver.licenseNumber.trim().isEmpty) {
      errors['licenseNumber'] = 'License number is required';
    }
    if (driver.licenseExpiry.trim().isEmpty) {
      errors['licenseExpiry'] = 'License expiry date is required';
    }
    return errors;
  }

  static Map<String, String> validateVehicleData(VehicleModel vehicle) {
    final errors = <String, String>{};
    if (vehicle.vehicleNumber.trim().isEmpty) {
      errors['vehicleNumber'] = 'Vehicle number is required';
    }
    if (vehicle.loadCapacity <= 0) {
      errors['loadCapacity'] = 'Load capacity must be greater than 0';
    }
    if (vehicle.licenseFrontUrl == null || vehicle.licenseFrontUrl!.isEmpty) {
      errors['licenseFrontUrl'] = 'Vehicle license front image is required';
    }
    if (vehicle.licenseBackUrl == null || vehicle.licenseBackUrl!.isEmpty) {
      errors['licenseBackUrl'] = 'Vehicle license back image is required';
    }
    return errors;
  }

  static Map<String, String> validateLoadData(LoadModel load) {
    final errors = <String, String>{};
    if (load.title.trim().isEmpty) {
      errors['title'] = 'Title is required';
    }
    if (load.pickupLocation.trim().isEmpty) {
      errors['pickupLocation'] = 'Pickup location is required';
    }
    if (load.deliveryLocation.trim().isEmpty) {
      errors['deliveryLocation'] = 'Delivery location is required';
    }
    if (load.weight <= 0) {
      errors['weight'] = 'Weight must be greater than 0';
    }
    if (load.budget <= 0) {
      errors['budget'] = 'Budget must be greater than 0';
    }
    if (load.pickupDate.isBefore(DateTime.now())) {
      errors['pickupDate'] = 'Pickup date cannot be in the past';
    }
    return errors;
  }

  static Future<String?> createLoad(LoadModel load) async {
    try {
      final loadData = load.toMap();
      loadData.remove('id');
      loadData['createdAt'] = FieldValue.serverTimestamp();
      loadData['updatedAt'] = FieldValue.serverTimestamp();
      final docRef = await _firestore.collection(loadsCollection).add(loadData);
      return docRef.id;
    } catch (e) {
      print('FirestoreService: Error creating load: $e');
      return null;
    }
  }

  static Future<List<LoadModel>> getAvailableLoads({
    String? location,
    LoadType? loadType,
    VehicleType? vehicleType,
    double? maxBudget,
    int limit = 50,
  }) async {
    try {
      Query query = _firestore
          .collection(loadsCollection)
          .where(
            'status',
            whereIn: [LoadStatus.posted.name, LoadStatus.bidding.name],
          )
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true);

      if (location != null && location.isNotEmpty) {
        query = query
            .where('pickupLocation', isGreaterThanOrEqualTo: location)
            .where('pickupLocation', isLessThan: location + '\uf8ff');
      }
      if (loadType != null)
        query = query.where('loadType', isEqualTo: loadType.name);
      if (vehicleType != null)
        query = query.where('vehicleType', isEqualTo: vehicleType.name);
      if (maxBudget != null)
        query = query.where('budget', isLessThanOrEqualTo: maxBudget);

      final snapshot = await query.limit(limit).get();
      return snapshot.docs
          .map(
            (doc) => LoadModel.fromMap({
              ...doc.data() as Map<String, dynamic>,
              'id': doc.id,
            }),
          )
          .toList();
    } catch (e) {
      print('FirestoreService: Error getting available loads: $e');
      return [];
    }
  }

  static Future<String?> submitBidModel(BidModel bid) async {
    try {
      final bidData = bid.toMap();
      bidData.remove('id');
      bidData['createdAt'] = FieldValue.serverTimestamp();
      final docRef = await _firestore.collection(bidsCollection).add(bidData);
      return docRef.id;
    } catch (e) {
      print('FirestoreService: Error submitting bid: $e');
      return null;
    }
  }

  static Future<List<BidModel>> getLoadBids(String loadId) async {
    try {
      final snapshot = await _firestore
          .collection(bidsCollection)
          .where('loadId', isEqualTo: loadId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => BidModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      print('FirestoreService: Error getting load bids: $e');
      return [];
    }
  }

  static Future<bool> acceptBid(String bidId, String loadId) async {
    try {
      final batch = _firestore.batch();
      final bidRef = _firestore.collection(bidsCollection).doc(bidId);
      batch.update(bidRef, {
        'status': BidStatus.accepted.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final loadRef = _firestore.collection(loadsCollection).doc(loadId);
      batch.update(loadRef, {
        'status': LoadStatus.assigned.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final otherBidsSnapshot = await _firestore
          .collection(bidsCollection)
          .where('loadId', isEqualTo: loadId)
          .where('status', isEqualTo: BidStatus.pending.name)
          .get();
      for (final doc in otherBidsSnapshot.docs) {
        if (doc.id != bidId) {
          batch.update(doc.reference, {
            'status': BidStatus.rejected.name,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      await batch.commit();
      return true;
    } catch (e) {
      print('FirestoreService: Error accepting bid: $e');
      return false;
    }
  }

  static Future<bool> hasDriverBidForLoad(
    String firebaseUid,
    String loadId,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(bidsCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .where('loadId', isEqualTo: loadId)
          .where('status', isEqualTo: BidStatus.pending.name)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('FirestoreService: Error checking driver bid: $e');
      return false;
    }
  }

  static Future<bool> incrementLoadViewCount(String loadId) async {
    try {
      await _firestore.collection(loadsCollection).doc(loadId).update({
        'viewCount': FieldValue.increment(1),
      });
      return true;
    } catch (e) {
      print('FirestoreService: Error incrementing load view count: $e');
      return false;
    }
  }

  static Future<String?> uploadDocument(
    String firebaseUid,
    String fileName,
    File file,
  ) async {
    try {
      // Validate file exists
      if (!await file.exists()) {
        print('FirestoreService: File does not exist: ${file.path}');
        return null;
      }

      // Validate file size (max 10MB)
      final fileSize = await file.length();
      if (fileSize > 10 * 1024 * 1024) {
        print(
          'FirestoreService: File size too large: ${fileSize / 1024 / 1024}MB',
        );
        return null;
      }

      final storageRef = _storage.ref().child(
        'documents/$firebaseUid/$fileName',
      );

      // Set metadata for better handling
      final metadata = SettableMetadata(
        contentType: _getContentType(fileName),
        cacheControl: 'max-age=3600',
      );

      // Upload file with timeout and proper error handling
      final UploadTask uploadTask = storageRef.putFile(file, metadata);

      // Wait for upload to complete with timeout
      final TaskSnapshot snapshot = await uploadTask
          .timeout(
            const Duration(minutes: 5),
            onTimeout: () {
              uploadTask.cancel();
              throw Exception('Upload timeout');
            },
          )
          .catchError((error) {
            // Handle specific Firebase Storage errors
            if (error is FirebaseException) {
              print(
                'FirestoreService: Firebase error: ${error.code} - ${error.message}',
              );
              throw error;
            }
            print('FirestoreService: Upload error: $error');
            throw error;
          });

      // Verify upload completed successfully
      if (snapshot.state != TaskState.success) {
        print('FirestoreService: Upload failed with state: ${snapshot.state}');
        return null;
      }

      // Get download URL with timeout
      final String downloadUrl = await snapshot.ref.getDownloadURL().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Download URL timeout');
        },
      );

      return downloadUrl;
    } catch (e) {
      print('FirestoreService: Error uploading document: $e');
      return null;
    }
  }

  /// Get content type based on file extension
  static String _getContentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'pdf':
        return 'application/pdf';
      default:
        return 'application/octet-stream';
    }
  }

  static Future<String?> saveDocumentMetadata({
    required String firebaseUid,
    required String documentType,
    required String fileName,
    required String downloadUrl,
    required int fileSize,
  }) async {
    try {
      final docRef = await _firestore.collection(documentsCollection).add({
        'driverId': firebaseUid,
        'documentType': documentType,
        'fileName': fileName,
        'downloadUrl': downloadUrl,
        'fileSize': fileSize,
        'uploadedAt': FieldValue.serverTimestamp(),
        'isVerified': false,
      });
      return docRef.id;
    } catch (e) {
      print('FirestoreService: Error saving document metadata: $e');
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getDriverDocuments(
    String firebaseUid,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(documentsCollection)
          .where('driverId', isEqualTo: firebaseUid)
          .orderBy('uploadedAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('FirestoreService: Error getting driver documents: $e');
      return [];
    }
  }

  static Stream<List<LoadModel>> availableLoadsStream({int limit = 50}) {
    return streamAvailableLoads(limit: limit);
  }

  static Stream<List<BidModel>> loadBidsStream(String loadId) {
    return _firestore
        .collection(bidsCollection)
        .where('loadId', isEqualTo: loadId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BidModel.fromMap({...doc.data(), 'id': doc.id}))
              .toList(),
        );
  }

  static double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371;
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);
    final double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) => degrees * (math.pi / 180);

  static String? getCurrentUserUid() => _auth.currentUser?.uid;

  static Future<bool> isFirebaseConnected() async {
    try {
      await _firestore.enableNetwork();
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> initializeFirestore() async => await initialize();

  static Future<void> dispose() async {
    try {
      await _firestore.disableNetwork();
    } catch (e) {
      print('FirestoreService: Error disposing: $e');
    }
  }
}
