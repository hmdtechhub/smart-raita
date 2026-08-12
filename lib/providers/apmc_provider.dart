import 'package:flutter/foundation.dart';
import '../models/apmc.dart';
import '../services/apmc_service.dart';
import '../services/karnataka_mandi_data.dart';

enum ApmcLoadStatus { idle, loading, loaded, error }

/// Reactive mandi (APMC) price board. Tries the live data.gov.in API first;
/// if it fails, times out, or returns nothing useful, falls back to a
/// realistic, district-rich Karnataka dataset so the screen always shows
/// something meaningful rather than an error page.
class ApmcProvider extends ChangeNotifier {
  ApmcProvider({ApmcService? service}) : _service = service ?? ApmcService();

  final ApmcService _service;

  List<ApmcRecord> records = [];
  ApmcLoadStatus status = ApmcLoadStatus.idle;
  String? errorMessage;
  bool usingFallback = false;
  String lastUpdatedLabel = '';
  String districtFilter = '';
  String commodityFilter = '';

  List<String> get districtSuggestions => KarnatakaMandiData.districts;

  Future<void> load() async {
    status = ApmcLoadStatus.loading;
    errorMessage = null;
    usingFallback = false;
    notifyListeners();

    try {
      final response = await _service.getPrices(
        limit: 500,
        district: districtFilter,
        commodity: commodityFilter,
      );
      if (response.records.isNotEmpty) {
        records = response.records;
        lastUpdatedLabel = response.updatedDate.isNotEmpty ? response.updatedDate : _todayLabel();
        status = ApmcLoadStatus.loaded;
      } else {
        _loadFallback();
      }
    } catch (e) {
      errorMessage = e.toString();
      _loadFallback();
    }
    notifyListeners();
  }

  void _loadFallback() {
    records = KarnatakaMandiData.records;
    usingFallback = true;
    lastUpdatedLabel = _todayLabel();
    status = ApmcLoadStatus.loaded;
  }

  String _todayLabel() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  void setDistrictFilter(String value) {
    districtFilter = value;
    notifyListeners();
  }

  void setCommodityFilter(String value) {
    commodityFilter = value;
    notifyListeners();
  }

  List<ApmcRecord> get filtered {
    return records.where((r) {
      final matchesDistrict =
          districtFilter.isEmpty || r.district.toLowerCase().contains(districtFilter.toLowerCase());
      final matchesCommodity =
          commodityFilter.isEmpty || r.commodity.toLowerCase().contains(commodityFilter.toLowerCase());
      return matchesDistrict && matchesCommodity;
    }).toList();
  }
}
