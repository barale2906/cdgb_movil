import 'package:flutter/foundation.dart';

/// Para qué se usa un proveedor.
enum SupplierType { inventory, expense, both }

/// Datos de un proveedor. El `PUT` los reemplaza todos.
@immutable
class SupplierDraft {
  const SupplierDraft({
    required this.name,
    this.type = SupplierType.both,
    this.taxId,
    this.contactName,
    this.phone,
    this.email,
    this.address,
    this.notes,
    this.isActive,
  });

  final String name;
  final SupplierType type;
  final String? taxId;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? address;
  final String? notes;

  /// Solo al editar.
  final bool? isActive;

  Map<String, dynamic> toJson() => {
    'name': name,
    'supplier_type': type.name,
    'tax_id': taxId,
    'contact_name': contactName,
    'phone': phone,
    'email': email,
    'address': address,
    'notes': notes,
    'is_active': ?isActive,
  };
}

/// Condiciones de suministro de una variante.
@immutable
class SupplierTermsDraft {
  const SupplierTermsDraft({
    this.supplierSku,
    this.presentationId,
    this.leadTimeDays = 0,
    this.unitPrice = 0,
    this.isPreferred = false,
  });

  final String? supplierSku;
  final int? presentationId;
  final int leadTimeDays;
  final double unitPrice;
  final bool isPreferred;

  /// Condiciones comunes, sin referencia ni presentación (asignación por
  /// categoría).
  Map<String, dynamic> toSharedJson() => {
    'lead_time_days': leadTimeDays,
    'unit_price': unitPrice,
    'is_preferred': isPreferred,
  };

  Map<String, dynamic> toJson() => {
    'supplier_sku': supplierSku,
    'product_presentation_id': presentationId,
    ...toSharedJson(),
  };
}
