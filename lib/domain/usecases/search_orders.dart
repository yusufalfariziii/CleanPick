import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../entities/order_entity.dart';

/// Pure business logic for searching completed orders by waste type label
/// or pickup date in several common formats.
class SearchOrders {
  const SearchOrders();

  List<OrderEntity> call({
    required List<OrderEntity> orders,
    required String query,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return orders;
    }

    return orders.where((order) {
      final serviceName = _wasteTypeName(order.wasteType).toLowerCase();
      final pickupDate = order.pickupDate;

      final searchableDates = <String>[
        DateFormat('dd MMM yyyy', 'id_ID').format(pickupDate).toLowerCase(),
        DateFormat('dd/MM/yyyy').format(pickupDate),
        DateFormat('yyyy-MM-dd').format(pickupDate),
      ];

      return serviceName.contains(normalizedQuery) ||
          searchableDates.any((date) => date.contains(normalizedQuery));
    }).toList();
  }

  String _wasteTypeName(WasteType wasteType) {
    switch (wasteType.toString().split('.').last) {
      case 'organik':
        return 'Organik';
      case 'anorganik':
        return 'Anorganik';
      case 'b3':
        return 'B3 (Bahaya)';
      case 'daurUlang':
        return 'Daur Ulang';
      default:
        return wasteType.toString().split('.').last;
    }
  }
}
