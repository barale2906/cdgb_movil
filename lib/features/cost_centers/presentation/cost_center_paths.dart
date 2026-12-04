import 'package:sga_bojanini/core/navigation/app_section.dart';

/// Rutas de administración de centros de costo, servicios, tarifas y
/// plantillas.
abstract final class CostCenterPaths {
  static final String _base = AppSection.costCenters.path;
  static final String centers = '$_base/centers';
  static final String services = '$_base/services';
  static final String procedures = '$_base/procedures';
  static final String templates = '$_base/templates';
  static final String newCenter = '$centers/new';
  static final String newService = '$services/new';
  static final String newTemplate = '$templates/new';

  static String editCenter(int id) => '$centers/$id/edit';
  static String newProcedure(int serviceId) => '$newService?parent=$serviceId';
  static String editService(int id) => '$services/$id/edit';
  static String prices(int procedureId) => '$procedures/$procedureId/prices';
  static String newPrice(int procedureId) => '${prices(procedureId)}/new';
  static String editPrice(int procedureId, int id) =>
      '${prices(procedureId)}/$id/edit';
  static String editTemplate(int id) => '$templates/$id/edit';
}

const costCenterViewPermission = 'centros_costo.ver';
const costCenterCreatePermission = 'centros_costo.crear';
const costCenterEditPermission = 'centros_costo.editar';
const costCenterDeletePermission = 'centros_costo.eliminar';
const serviceViewPermission = 'servicios_medicos.ver';
const serviceCreatePermission = 'servicios_medicos.crear';
const serviceEditPermission = 'servicios_medicos.editar';
const serviceDeletePermission = 'servicios_medicos.eliminar';
const priceViewPermission = 'procedimientos.ver';
const priceCreatePermission = 'procedimientos.crear';
const priceEditPermission = 'procedimientos.editar';
const priceDeletePermission = 'procedimientos.eliminar';
const templateViewPermission = 'plantillas_clinicas.ver';
const templateCreatePermission = 'plantillas_clinicas.crear';
const templateEditPermission = 'plantillas_clinicas.editar';
const templateDeletePermission = 'plantillas_clinicas.eliminar';
