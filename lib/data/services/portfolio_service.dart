import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import 'auth_service.dart';

class PortfolioService {
  final String baseUrl = AppConstants.baseUrl;
  final Duration timeout = const Duration(seconds: 30);

  // Get portfolio data
  Future<Map<String, dynamic>> getPortfolioData() async {
    try {
      final token = await AuthService.getAuthToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/get_portfolio.php'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(timeout);

      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['success']) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch portfolio data');
      }
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }
  }

  // Get investments list
  Future<Map<String, dynamic>> getInvestments() async {
    try {
      final portfolioData = await getPortfolioData();
      return {
        'success': true,
        'data': portfolioData['data']['investments'] ?? [],
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Get transactions
  Future<Map<String, dynamic>> getTransactions() async {
    try {
      final portfolioData = await getPortfolioData();
      return {
        'success': true,
        'data': portfolioData['data']['recent_earnings'] ?? [],
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Add new investment
  Future<Map<String, dynamic>> addInvestment(Map<String, dynamic> investmentData) async {
    try {
      final token = await AuthService.getAuthToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/add_investment.php'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(investmentData),
      ).timeout(timeout);

      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['success']) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to add investment');
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Update investment
  Future<Map<String, dynamic>> updateInvestment(String investmentId, Map<String, dynamic> investmentData) async {
    try {
      final token = await AuthService.getAuthToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/api/update_investment.php?id=$investmentId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(investmentData),
      ).timeout(timeout);

      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['success']) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to update investment');
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Delete investment
  Future<Map<String, dynamic>> deleteInvestment(String investmentId) async {
    try {
      final token = await AuthService.getAuthToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/api/delete_investment.php?id=$investmentId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(timeout);

      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['success']) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to delete investment');
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Get portfolio summary
  Future<Map<String, dynamic>> getPortfolioSummary() async {
    try {
      final portfolioData = await getPortfolioData();
      final summary = portfolioData['data']['summary'];
      
      return {
        'success': true,
        'data': {
          'totalInvested': summary['total_invested'],
          'currentValue': summary['current_value'],
          'totalProfit': summary['total_profit'],
          'profitPercentage': summary['profit_percentage'],
          'todayEarnings': summary['today_earnings'],
          'activeInvestments': summary['active_investments'],
          'totalInvestments': summary['total_investments'],
        },
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Get earnings history
  Future<Map<String, dynamic>> getEarningsHistory() async {
    try {
      final portfolioData = await getPortfolioData();
      return {
        'success': true,
        'data': portfolioData['data']['earnings_history'] ?? [],
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Get portfolio history
  Future<Map<String, dynamic>> getPortfolioHistory() async {
    try {
      final portfolioData = await getPortfolioData();
      return {
        'success': true,
        'data': portfolioData['data']['portfolio_history'] ?? [],
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Get category distribution
  Future<Map<String, dynamic>> getCategoryDistribution() async {
    try {
      final portfolioData = await getPortfolioData();
      return {
        'success': true,
        'data': portfolioData['data']['category_distribution'] ?? [],
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

}
