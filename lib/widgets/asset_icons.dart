import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';

extension AssetIcon on AssetClass {
  IconData get icon => switch (this) {
    AssetClass.person => Icons.directions_walk_rounded,
    AssetClass.bicycle => Icons.directions_bike_rounded,
    AssetClass.car => Icons.directions_car_rounded,
    AssetClass.motorcycle => Icons.two_wheeler_rounded,
    AssetClass.bus => Icons.directions_bus_rounded,
    AssetClass.truck => Icons.local_shipping_rounded,
    AssetClass.trafficLight => Icons.traffic_rounded,
    AssetClass.fireHydrant => Icons.fire_hydrant_alt_rounded,
    AssetClass.stopSign => Icons.back_hand_rounded,
    AssetClass.bench => Icons.chair_alt_rounded,
    AssetClass.tree => Icons.park_rounded,
    AssetClass.billboard => Icons.featured_video_rounded,
    AssetClass.building => Icons.apartment_rounded,
  };
}
