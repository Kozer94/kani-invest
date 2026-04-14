import '../models/dashboard_data.dart';
import '../services/api_service.dart';

class DashboardRepository {
  static Future<DashboardData?> getDashboardData() async {
    final response = await ApiService.getDashboardData();
    
    if (response['success'] == true) {
      return DashboardData.fromJson(response['data'] ?? response);
    }
    
    return null;
  }

  static Future<bool> checkConnection() async {
    return await ApiService.checkConnection();
  }

  static Future<Map<String, dynamic>?> getAnalytics() async {
    final response = await ApiService.getAnalytics();
    
    if (response['success'] == true) {
      return response['data'] ?? response;
    }
    
    return null;
  }

  static Future<List<Map<String, dynamic>>?> getReports() async {
    final response = await ApiService.getReports();
    
    if (response['success'] == true) {
      return List<Map<String, dynamic>>.from(response['reports'] ?? []);
    }
    
    return null;
  }
}
