import 'package:freezed_annotation/freezed_annotation.dart';

part 'site.freezed.dart';
part 'site.g.dart';

/// Sede de la institución: cada almacén y cada activo pertenece a una.
@freezed
abstract class Site with _$Site {
  const factory Site({
    required int id,
    required String name,
    String? address,
    @Default(true) bool isActive,
    @Default(0) int warehousesCount,
    @Default(0) int assetsCount,

    /// Sitios dentro de la sede donde se ubican los activos.
    @Default([]) List<SitePlace> places,
  }) = _Site;

  factory Site.fromJson(Map<String, dynamic> json) => _$SiteFromJson(json);
}

@freezed
abstract class SitePlace with _$SitePlace {
  const factory SitePlace({
    required int id,
    required String name,
    @Default(true) bool isActive,
    @Default(0) int assetsCount,
  }) = _SitePlace;

  factory SitePlace.fromJson(Map<String, dynamic> json) =>
      _$SitePlaceFromJson(json);
}
