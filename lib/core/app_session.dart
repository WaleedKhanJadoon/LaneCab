import 'company_config.dart';

class AppSession {
  CompanyConfig? config;

  void setCompanyConfig(CompanyConfig cfg) {
    config = cfg;
  }

  void clear() {
    config = null;
  }
}

final appSession = AppSession();
