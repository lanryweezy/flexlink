class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:8000'; // Change for production
  static const String apiVersion = '/api/v1';
  
  // API Endpoints
  static const String loginEndpoint = '/users/login';
  static const String registerEndpoint = '/users/register';
  static const String userProfileEndpoint = '/users/profile';
  static const String billersEndpoint = '/billers';
  static const String monoEndpoint = '/mono';
  static const String aiEndpoint = '/ai';
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String languageKey = 'app_language';
  static const String themeKey = 'app_theme';
  
  // Nigerian Banks
  static const List<String> nigerianBanks = [
    'Access Bank',
    'First Bank',
    'GTBank',
    'UBA',
    'Zenith Bank',
    'Stanbic IBTC',
    'Fidelity Bank',
    'Union Bank',
    'Wema Bank',
    'Polaris Bank',
    'Keystone Bank',
    'FCMB',
    'Ecobank',
    'Heritage Bank',
    'Sterling Bank',
  ];
  
  // Mobile Networks
  static const List<String> mobileNetworks = [
    'MTN',
    'Airtel',
    'Glo',
    '9mobile',
  ];
  
  // Electricity Distribution Companies
  static const List<String> electricityDiscos = [
    'Ikeja Electric',
    'Eko Electricity',
    'Kano Electricity',
    'Kaduna Electricity',
    'Port Harcourt Electricity',
    'Jos Electricity',
    'Maiduguri Electricity',
    'Yola Electricity',
    'Abuja Electricity',
    'Enugu Electricity',
    'Ibadan Electricity',
    'Benin Electricity',
  ];
  
  // Data Bundle Types
  static const Map<String, List<Map<String, dynamic>>> dataBundles = {
    'MTN': [
      {'name': '1GB', 'price': 200.0, 'validity': '30 days'},
      {'name': '2GB', 'price': 350.0, 'validity': '30 days'},
      {'name': '5GB', 'price': 800.0, 'validity': '30 days'},
      {'name': '10GB', 'price': 1500.0, 'validity': '30 days'},
    ],
    'Airtel': [
      {'name': '1GB', 'price': 200.0, 'validity': '30 days'},
      {'name': '2GB', 'price': 350.0, 'validity': '30 days'},
      {'name': '5GB', 'price': 800.0, 'validity': '30 days'},
      {'name': '10GB', 'price': 1500.0, 'validity': '30 days'},
    ],
    'Glo': [
      {'name': '1GB', 'price': 180.0, 'validity': '30 days'},
      {'name': '2GB', 'price': 320.0, 'validity': '30 days'},
      {'name': '5GB', 'price': 750.0, 'validity': '30 days'},
      {'name': '10GB', 'price': 1400.0, 'validity': '30 days'},
    ],
    '9mobile': [
      {'name': '1GB', 'price': 190.0, 'validity': '30 days'},
      {'name': '2GB', 'price': 330.0, 'validity': '30 days'},
      {'name': '5GB', 'price': 780.0, 'validity': '30 days'},
      {'name': '10GB', 'price': 1450.0, 'validity': '30 days'},
    ],
  };
  
  // Airtime Amounts
  static const List<double> airtimeAmounts = [
    50.0, 100.0, 200.0, 500.0, 1000.0, 2000.0, 5000.0, 10000.0
  ];
  
  // App Configuration
  static const int sessionTimeoutMinutes = 60;
  static const int maxRetryAttempts = 3;
  static const Duration requestTimeout = Duration(seconds: 30);
  
  // Validation Patterns
  static const String phonePattern = r'^(\+234|0)[789][01]\d{8}$';
  static const String emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String nubanPattern = r'^\d{10}$';
  
  // Error Messages
  static const String networkError = 'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String invalidCredentials = 'Invalid email or password.';
  static const String sessionExpired = 'Session expired. Please login again.';
} 