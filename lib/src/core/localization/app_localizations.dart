import 'package:intl/intl.dart';

class AppLocalizations {
  static String _currentLanguage = 'en';

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      // Dashboard
      'dashboard.title': 'Driver Dashboard',
      'dashboard.driver': 'Driver',
      'dashboard.rating': 'Rating',
      'dashboard.on_duty': 'On Duty',
      'dashboard.online': 'Online',
      'dashboard.offline': 'Offline',
      'dashboard.gps': 'GPS',
      'dashboard.daily': 'Daily',
      'dashboard.weekly': 'Weekly',
      'dashboard.completed': 'Completed',
      'dashboard.emergency': 'Emergency / Panic',

      // Map
      'map.title': 'Map',
      'map.active_ride': 'Active Ride',
      'map.fit_route': 'Fit Route',
      'map.you': 'You',
      'map.pickup': 'Pickup',
      'map.dropoff': 'Dropoff',

      // Bookings
      'bookings.title': 'Bookings',
      'bookings.new_jobs': 'New Jobs',
      'bookings.accepted_jobs': 'Accepted Jobs',
      'bookings.accept': 'Accept',
      'bookings.reject': 'Reject',

      // Earnings
      'earnings.title': 'Earnings',
      'earnings.total': 'Total Earnings',
      'earnings.trips': 'Trips',
      'earnings.avg_trip': 'Avg/Trip',
      'earnings.efficiency': 'Efficiency',
      'earnings.breakdown': 'Earnings Breakdown',
      'earnings.base_fare': 'Base Fare',
      'earnings.surge': 'Surge Pricing',
      'earnings.tips': 'Tips',
      'earnings.top_days': 'Top Earning Days',

      // Expenses
      'expenses.title': 'My Expenses',
      'expenses.fuel': 'Fuel',
      'expenses.maintenance': 'Maintenance',
      'expenses.insurance': 'Insurance',
      'expenses.toll': 'Toll',
      'expenses.parking': 'Parking',
      'expenses.cleaning': 'Cleaning',
      'expenses.other': 'Other',
      'expenses.total': 'Total Expenses',
      'expenses.add': 'Add Expense',
      'expenses.edit': 'Edit Expense',
      'expenses.delete': 'Delete',
      'expenses.description': 'Description',
      'expenses.amount': 'Amount',

      // Profile
      'profile.title': 'Profile',
      'profile.settings': 'Settings',
      'profile.dark_mode': 'Dark Mode',
      'profile.notifications': 'Push Notifications',
      'profile.sound': 'Sound',
      'profile.about': 'About',
      'profile.logout': 'Logout',
      'profile.are_you_sure': 'Are you sure you want to logout?',

      // Auth
      'auth.login': 'Login',
      'auth.otp': 'OTP Verification',
      'auth.phone': 'Phone Number',
      'auth.company_code': 'Company Code',
      'auth.driver_id': 'Driver ID',
      'auth.password': 'Password',
      'auth.remember_me': 'Remember Me',
      'auth.forgot_password': 'Forgot Password?',
      'auth.verify_otp': 'Verify OTP',
      'auth.resend': 'Resend OTP',
      'auth.enter_code': 'Enter 6-digit code',
    },
    'es': {
      // Dashboard
      'dashboard.title': 'Panel del Conductor',
      'dashboard.driver': 'Conductor',
      'dashboard.rating': 'Calificación',
      'dashboard.on_duty': 'En Servicio',
      'dashboard.online': 'En Línea',
      'dashboard.offline': 'Fuera de Línea',
      'dashboard.gps': 'GPS',
      'dashboard.daily': 'Diario',
      'dashboard.weekly': 'Semanal',
      'dashboard.completed': 'Completado',
      'dashboard.emergency': 'Emergencia / Pánico',

      // Map
      'map.title': 'Mapa',
      'map.active_ride': 'Viaje Activo',
      'map.fit_route': 'Ajustar Ruta',
      'map.you': 'Tú',
      'map.pickup': 'Recogida',
      'map.dropoff': 'Destino',

      // Bookings
      'bookings.title': 'Reservas',
      'bookings.new_jobs': 'Nuevos Trabajos',
      'bookings.accepted_jobs': 'Trabajos Aceptados',
      'bookings.accept': 'Aceptar',
      'bookings.reject': 'Rechazar',

      // Earnings
      'earnings.title': 'Ganancias',
      'earnings.total': 'Ganancias Totales',
      'earnings.trips': 'Viajes',
      'earnings.avg_trip': 'Promedio/Viaje',
      'earnings.efficiency': 'Eficiencia',
      'earnings.breakdown': 'Desglose de Ganancias',
      'earnings.base_fare': 'Tarifa Base',
      'earnings.surge': 'Precios de Sobretensión',
      'earnings.tips': 'Propinas',
      'earnings.top_days': 'Días de Mayor Ganancia',

      // Expenses
      'expenses.title': 'Mis Gastos',
      'expenses.fuel': 'Combustible',
      'expenses.maintenance': 'Mantenimiento',
      'expenses.insurance': 'Seguro',
      'expenses.toll': 'Peaje',
      'expenses.parking': 'Estacionamiento',
      'expenses.cleaning': 'Limpieza',
      'expenses.other': 'Otro',
      'expenses.total': 'Gastos Totales',
      'expenses.add': 'Agregar Gasto',
      'expenses.edit': 'Editar Gasto',
      'expenses.delete': 'Eliminar',
      'expenses.description': 'Descripción',
      'expenses.amount': 'Cantidad',

      // Profile
      'profile.title': 'Perfil',
      'profile.settings': 'Configuración',
      'profile.dark_mode': 'Modo Oscuro',
      'profile.notifications': 'Notificaciones Push',
      'profile.sound': 'Sonido',
      'profile.about': 'Acerca de',
      'profile.logout': 'Cerrar Sesión',
      'profile.are_you_sure': '¿Está seguro de que desea cerrar sesión?',

      // Auth
      'auth.login': 'Iniciar Sesión',
      'auth.otp': 'Verificación OTP',
      'auth.phone': 'Número de Teléfono',
      'auth.company_code': 'Código de Empresa',
      'auth.driver_id': 'ID del Conductor',
      'auth.password': 'Contraseña',
      'auth.remember_me': 'Recuérdame',
      'auth.forgot_password': '¿Olvidó su contraseña?',
      'auth.verify_otp': 'Verificar OTP',
      'auth.resend': 'Reenviar OTP',
      'auth.enter_code': 'Ingrese código de 6 dígitos',
    },
    'ar': {
      // Dashboard
      'dashboard.title': 'لوحة تحكم السائق',
      'dashboard.driver': 'السائق',
      'dashboard.rating': 'التقييم',
      'dashboard.on_duty': 'في الخدمة',
      'dashboard.online': 'متصل',
      'dashboard.offline': 'غير متصل',
      'dashboard.gps': 'GPS',
      'dashboard.daily': 'يومي',
      'dashboard.weekly': 'أسبوعي',
      'dashboard.completed': 'مكتمل',
      'dashboard.emergency': 'حالة طوارئ / ذعر',

      // Map
      'map.title': 'الخريطة',
      'map.active_ride': 'الرحلة النشطة',
      'map.fit_route': 'ملاءمة المسار',
      'map.you': 'أنت',
      'map.pickup': 'الاستلام',
      'map.dropoff': 'الإنزال',

      // Bookings
      'bookings.title': 'الحجوزات',
      'bookings.new_jobs': 'وظائف جديدة',
      'bookings.accepted_jobs': 'الوظائف المقبولة',
      'bookings.accept': 'قبول',
      'bookings.reject': 'رفض',

      // Earnings
      'earnings.title': 'الأرباح',
      'earnings.total': 'إجمالي الأرباح',
      'earnings.trips': 'الرحلات',
      'earnings.avg_trip': 'متوسط / الرحلة',
      'earnings.efficiency': 'الكفاءة',
      'earnings.breakdown': 'تحليل الأرباح',
      'earnings.base_fare': 'الأجرة الأساسية',
      'earnings.surge': 'تسعير الارتفاع',
      'earnings.tips': 'الحوافز',
      'earnings.top_days': 'أيام الربح العالي',

      // Expenses
      'expenses.title': 'نفقاتي',
      'expenses.fuel': 'الوقود',
      'expenses.maintenance': 'الصيانة',
      'expenses.insurance': 'التأمين',
      'expenses.toll': 'الرسوم',
      'expenses.parking': 'الوقوف',
      'expenses.cleaning': 'التنظيف',
      'expenses.other': 'آخرى',
      'expenses.total': 'إجمالي النفقات',
      'expenses.add': 'إضافة مصروف',
      'expenses.edit': 'تعديل المصروف',
      'expenses.delete': 'حذف',
      'expenses.description': 'الوصف',
      'expenses.amount': 'المبلغ',

      // Profile
      'profile.title': 'الملف الشخصي',
      'profile.settings': 'الإعدادات',
      'profile.dark_mode': 'الوضع الداكن',
      'profile.notifications': 'إشعارات الدفع',
      'profile.sound': 'الصوت',
      'profile.about': 'حول',
      'profile.logout': 'تسجيل الخروج',
      'profile.are_you_sure': 'هل أنت متأكد من رغبتك في تسجيل الخروج؟',

      // Auth
      'auth.login': 'تسجيل الدخول',
      'auth.otp': 'التحقق من OTP',
      'auth.phone': 'رقم الهاتف',
      'auth.company_code': 'رمز الشركة',
      'auth.driver_id': 'معرف السائق',
      'auth.password': 'كلمة المرور',
      'auth.remember_me': 'تذكرني',
      'auth.forgot_password': 'هل نسيت كلمة المرور؟',
      'auth.verify_otp': 'التحقق من OTP',
      'auth.resend': 'إعادة إرسال OTP',
      'auth.enter_code': 'أدخل رمز 6 أرقام',
    },
  };

  static String get currentLanguage => _currentLanguage;

  static void setLanguage(String language) {
    if (_translations.containsKey(language)) {
      _currentLanguage = language;
    }
  }

  static String translate(String key) {
    final langMap = _translations[_currentLanguage] ?? _translations['en']!;
    return langMap[key] ?? key;
  }

  static String t(String key) => translate(key);

  static List<String> getSupportedLanguages() => _translations.keys.toList();

  static String getLanguageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'es':
        return 'Español';
      case 'ar':
        return 'العربية';
      default:
        return code;
    }
  }

  // Format currency
  static String formatCurrency(double amount, {String? locale}) {
    final format = NumberFormat.currency(
      symbol: '£',
      locale: locale ?? _currentLanguage,
    );
    return format.format(amount);
  }

  // Format date
  static String formatDate(DateTime date, {String? locale}) {
    final dateFormat = DateFormat('yMMMd', locale ?? _currentLanguage);
    return dateFormat.format(date);
  }

  // Format time
  static String formatTime(DateTime time, {String? locale}) {
    final timeFormat = DateFormat('jm', locale ?? _currentLanguage);
    return timeFormat.format(time);
  }
}
