import 'package:equatable/equatable.dart';

class Store extends Equatable {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radius; // in meters
  final String address;

  const Store({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.radius = 100.0,
    required this.address,
  });

  @override
  List<Object?> get props => [id, name, latitude, longitude, radius, address];
}
