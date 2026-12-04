import 'package:equatable/equatable.dart';

import '../../domain/entities/superapp_profile_model.dart';
import 'profile_image_url.dart';

class UserLevelResponse extends Equatable {
  final String? level;
  final int? position;
  final String? product;

  const UserLevelResponse({this.level, this.position, this.product});

  factory UserLevelResponse.fromJson(Map<String, dynamic> json) {
    return UserLevelResponse(
      level: json['level'],
      position: json['position'],
      product: json['product'],
    );
  }

  Map<String, dynamic> toJson() => {
        'level': level,
        'position': position,
        'product': product,
      };

  UserLevelModel toEntity() {
    return UserLevelModel(level: level, position: position, product: product);
  }

  @override
  List<Object?> get props => [level, position, product];
}

class ProductMailVerificationResponse extends Equatable {
  final String? productName;
  final bool? isVerified;

  const ProductMailVerificationResponse({this.productName, this.isVerified});

  factory ProductMailVerificationResponse.fromJson(Map<String, dynamic> json) {
    return ProductMailVerificationResponse(
      productName: json['product_name'],
      isVerified: json['is_verified'],
    );
  }

  Map<String, dynamic> toJson() => {
        'product_name': productName,
        'is_verified': isVerified,
      };

  ProductMailVerificationModel toEntity() {
    return ProductMailVerificationModel(
        productName: productName, isVerified: isVerified);
  }

  @override
  List<Object?> get props => [productName, isVerified];
}

class BusinessProfileResponse extends Equatable {
  final String? businessLogo;
  final String? brandName;
  final String? location;
  final String? businessPhone;
  final String? businessSector;

  const BusinessProfileResponse({
    this.businessLogo,
    this.brandName,
    this.location,
    this.businessPhone,
    this.businessSector,
  });

  factory BusinessProfileResponse.fromJson(Map<String, dynamic> json) {
    String? firstValue(List<String> keys) {
      for (final key in keys) {
        final value = json[key]?.toString().trim();
        if (value != null && value.isNotEmpty) return value;
      }
      return null;
    }

    final logoUrl =
        resolveProfileImageUrl(firstValue(['business_logo', 'logo']));
    return BusinessProfileResponse(
      businessLogo: logoUrl,
      brandName: firstValue(['brand_name']),
      location: firstValue(['location', 'business_location']),
      businessPhone:
          firstValue(['business_phone', 'no_hp_business', 'pic_phone']),
      businessSector: firstValue(['business_sector', 'partner_category_name']),
    );
  }

  Map<String, dynamic> toJson() => {
        'business_logo': businessLogo,
        'brand_name': brandName,
        'location': location,
        'business_phone': businessPhone,
        'business_sector': businessSector,
      };

  BusinessProfileModel toEntity() => BusinessProfileModel(
        businessLogo: businessLogo,
        brandName: brandName,
        location: location,
        businessPhone: businessPhone,
        businessSector: businessSector,
      );

  @override
  List<Object?> get props => [
        businessLogo,
        brandName,
        location,
        businessPhone,
        businessSector,
      ];
}

class SuperappProfileResponse extends Equatable {
  final int? id;
  final String? roleName;
  final String? username;
  final int? status;
  final String? email;
  final int? roleId;
  final String? fullName;
  final String? noHp;
  final String? address;
  final String? photoProfileUrl;
  final String? birthDate;
  final int? gender;
  final int? saldo;
  final int? kompoints;
  final int? isKomship;
  final int? isKompack;
  final int? isKomplace;
  final int? isAffiliate;
  final int? isKomcards;
  final int? isKomchat;
  final int? isKomtim;
  final String? accountStatus;
  final bool? isKtpVerified;
  final int? verificationKtpStatus;
  final bool? partnerIsTrackingSales;
  final List<ProductMailVerificationResponse> productMailVerifications;
  final List<UserLevelResponse> userLevels;
  final BusinessProfileResponse? businessProfile;

  const SuperappProfileResponse({
    this.id,
    this.roleName,
    this.username,
    this.status,
    this.email,
    this.roleId,
    this.fullName,
    this.noHp,
    this.address,
    this.photoProfileUrl,
    this.birthDate,
    this.gender,
    this.saldo,
    this.kompoints,
    this.isKomship,
    this.isKompack,
    this.isKomplace,
    this.isAffiliate,
    this.isKomcards,
    this.isKomchat,
    this.isKomtim,
    this.accountStatus,
    this.isKtpVerified,
    this.verificationKtpStatus,
    this.partnerIsTrackingSales,
    this.productMailVerifications = const [],
    this.userLevels = const [],
    this.businessProfile,
  });

  factory SuperappProfileResponse.fromJson(Map<String, dynamic> json) {
    return SuperappProfileResponse(
      id: json['id'],
      roleName: json['role_name'],
      username: json['username'],
      status: json['status'],
      email: json['email'],
      roleId: json['role_id'],
      fullName: json['full_name'],
      noHp: json['no_hp'],
      address: json['address'],
      photoProfileUrl:
          resolveProfileImageUrl(json['photo_profile_url']?.toString()),
      birthDate: json['birth_date'],
      gender: json['gender'],
      saldo: json['saldo'],
      kompoints: json['kompoints'],
      isKomship: json['is_komship'],
      isKompack: json['is_kompack'],
      isKomplace: json['is_komplace'],
      isAffiliate: json['is_affiliate'],
      isKomcards: json['is_komcards'],
      isKomchat: json['is_komchat'],
      isKomtim: json['is_komtim'],
      accountStatus: json['account_status'],
      isKtpVerified: json['is_ktp_verified'],
      verificationKtpStatus: json['verification_ktp_status'] != null
          ? int.tryParse(json['verification_ktp_status'].toString())
          : (json['ktp_verification_status'] != null
              ? int.tryParse(json['ktp_verification_status'].toString())
              : null),
      partnerIsTrackingSales:
          _parseNullableBool(json['partner_is_tracking_sales']),
      productMailVerifications: (json['product_mail_verifications'] as List?)
              ?.map((e) => ProductMailVerificationResponse.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          [],
      userLevels: (json['user_levels'] as List?)
              ?.map(
                  (e) => UserLevelResponse.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      businessProfile: json['business_profile'] is Map<String, dynamic>
          ? BusinessProfileResponse.fromJson(
              json['business_profile'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Untuk cache lokal — TIDAK menyimpan saldo (finansial)
  Map<String, dynamic> toJsonCache() => {
        'id': id,
        'role_name': roleName,
        'username': username,
        'status': status,
        'email': email,
        'role_id': roleId,
        'full_name': fullName,
        'no_hp': noHp,
        'address': address,
        'photo_profile_url': photoProfileUrl,
        'birth_date': birthDate,
        'gender': gender,
        // saldo & kompoints sengaja tidak di-cache
        'is_komship': isKomship,
        'is_kompack': isKompack,
        'is_komplace': isKomplace,
        'is_affiliate': isAffiliate,
        'is_komcards': isKomcards,
        'is_komchat': isKomchat,
        'is_komtim': isKomtim,
        'account_status': accountStatus,
        'is_ktp_verified': isKtpVerified,
        'verification_ktp_status': verificationKtpStatus,
        'partner_is_tracking_sales': partnerIsTrackingSales,
        'product_mail_verifications':
            productMailVerifications.map((e) => e.toJson()).toList(),
        'user_levels': userLevels.map((e) => e.toJson()).toList(),
        'business_profile': businessProfile?.toJson(),
      };

  /// Parse dari cache lokal (saldo akan null — perlu di-fetch dari API)
  factory SuperappProfileResponse.fromJsonCache(Map<String, dynamic> json) {
    return SuperappProfileResponse(
      id: json['id'],
      roleName: json['role_name'],
      username: json['username'],
      status: json['status'],
      email: json['email'],
      roleId: json['role_id'],
      fullName: json['full_name'],
      noHp: json['no_hp'],
      address: json['address'],
      photoProfileUrl:
          resolveProfileImageUrl(json['photo_profile_url']?.toString()),
      birthDate: json['birth_date'],
      gender: json['gender'],
      saldo: null, // saldo tidak pernah di-cache
      kompoints: null,
      isKomship: json['is_komship'],
      isKompack: json['is_kompack'],
      isKomplace: json['is_komplace'],
      isAffiliate: json['is_affiliate'],
      isKomcards: json['is_komcards'],
      isKomchat: json['is_komchat'],
      isKomtim: json['is_komtim'],
      accountStatus: json['account_status'],
      isKtpVerified: json['is_ktp_verified'],
      verificationKtpStatus: json['verification_ktp_status'] != null
          ? int.tryParse(json['verification_ktp_status'].toString())
          : (json['ktp_verification_status'] != null
              ? int.tryParse(json['ktp_verification_status'].toString())
              : null),
      partnerIsTrackingSales:
          _parseNullableBool(json['partner_is_tracking_sales']),
      productMailVerifications: (json['product_mail_verifications'] as List?)
              ?.map((e) => ProductMailVerificationResponse.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          [],
      userLevels: (json['user_levels'] as List?)
              ?.map(
                  (e) => UserLevelResponse.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      businessProfile: json['business_profile'] is Map<String, dynamic>
          ? BusinessProfileResponse.fromJson(
              json['business_profile'] as Map<String, dynamic>)
          : null,
    );
  }

  SuperappProfileModel toEntity() {
    return SuperappProfileModel(
      id: id,
      roleName: roleName,
      username: username,
      status: status,
      email: email,
      roleId: roleId,
      fullName: fullName,
      noHp: noHp,
      address: address,
      photoProfileUrl: photoProfileUrl,
      birthDate: birthDate,
      gender: gender,
      saldo: saldo,
      kompoints: kompoints,
      isKomship: isKomship,
      isKompack: isKompack,
      isKomplace: isKomplace,
      isAffiliate: isAffiliate,
      isKomcards: isKomcards,
      isKomchat: isKomchat,
      isKomtim: isKomtim,
      accountStatus: accountStatus,
      isKtpVerified: isKtpVerified,
      verificationKtpStatus: verificationKtpStatus,
      partnerIsTrackingSales: partnerIsTrackingSales,
      productMailVerifications:
          productMailVerifications.map((e) => e.toEntity()).toList(),
      userLevels: userLevels.map((e) => e.toEntity()).toList(),
      businessProfile: businessProfile?.toEntity(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        roleName,
        username,
        status,
        email,
        roleId,
        fullName,
        noHp,
        address,
        photoProfileUrl,
        birthDate,
        gender,
        saldo,
        kompoints,
        isKomship,
        isKompack,
        isKomplace,
        isAffiliate,
        isKomcards,
        isKomchat,
        isKomtim,
        accountStatus,
        isKtpVerified,
        verificationKtpStatus,
        partnerIsTrackingSales,
        productMailVerifications,
        userLevels,
        businessProfile,
      ];
}

bool? _parseNullableBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value == 1;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return null;
}
