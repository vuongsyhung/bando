class RideRequestRead {
  final String id;
  final String customerName;
  final String customerPhone;
  final String pickupLocation;
  final String dropoffLocation;
  final String vehicleType;
  final int seatCount;
  final String requesterName;
  final String requesterPhone;
  final num fareAmount;
  final String payerName;
  final int paymentMethod;
  final String payerPhone;
  final String createdAt;

  RideRequestRead({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.vehicleType,
    required this.seatCount,
    required this.requesterName,
    required this.requesterPhone,
    required this.fareAmount,
    required this.payerName,
    required this.paymentMethod,
    required this.payerPhone,
    required this.createdAt,
  });

  factory RideRequestRead.fromJson(Map<String, dynamic> j) => RideRequestRead(
    id: j['id'],
    customerName: j['customerName'],
    customerPhone: j['customerPhone'],
    pickupLocation: j['pickupLocation'],
    dropoffLocation: j['dropoffLocation'],
    vehicleType: j['vehicleType'],
    seatCount: j['seatCount'],
    requesterName: j['requesterName'],
    requesterPhone: j['requesterPhone'],
    fareAmount: j['fareAmount'],
    payerName: j['payerName'],
    paymentMethod: j['paymentMethod'],
    payerPhone: j['payerPhone'],
    createdAt: j['createdAt'],
  );
}

class RideRequestCreate {
  String customerName;
  String customerPhone;
  String pickupLocation;
  String dropoffLocation;
  String vehicleType;
  int seatCount;
  String requesterName;
  String requesterPhone;
  num fareAmount;
  String payerName;
  int paymentMethod;
  String payerPhone;

  RideRequestCreate({
    this.customerName = '',
    this.customerPhone = '',
    this.pickupLocation = '',
    this.dropoffLocation = '',
    this.vehicleType = '',
    this.seatCount = 4,
    this.requesterName = '',
    this.requesterPhone = '',
    this.fareAmount = 0,
    this.payerName = '',
    this.paymentMethod = 0,
    this.payerPhone = '',
  });

  Map<String, dynamic> toJson() => {
    'customerName': customerName,
    'customerPhone': customerPhone,
    'pickupLocation': pickupLocation,
    'dropoffLocation': dropoffLocation,
    'vehicleType': vehicleType,
    'seatCount': seatCount,
    'requesterName': requesterName,
    'requesterPhone': requesterPhone,
    'fareAmount': fareAmount,
    'payerName': payerName,
    'paymentMethod': paymentMethod,
    'payerPhone': payerPhone,
  };
}
