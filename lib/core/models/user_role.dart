enum UserRole {
  customer,
  host;

  static UserRole fromString(String? role) {
    if (role == null) return UserRole.customer;
    final normalized = role.trim().toUpperCase();
    if (normalized == 'HOST' || normalized == 'VENDOR' || normalized == 'OWNER') {
      return UserRole.host;
    }
    return UserRole.customer;
  }

  String toServerString() {
    switch (this) {
      case UserRole.customer:
        return 'CUSTOMER';
      case UserRole.host:
        return 'HOST';
    }
  }

  bool get isCustomer => this == UserRole.customer;
  bool get isHost => this == UserRole.host;
}
