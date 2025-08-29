import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/app_updateCheck.dart';
import '../services/app_maintenanceCheck.dart';

void inAppUpdate(BuildContext context) async {
  // Check for app maintenance first
  AppMaintenanceCheck maintenanceCheck = AppMaintenanceCheck();
  await maintenanceCheck.checkMaintenance(context);

  // Then check for app updates
  AppUpdateCheck updateCheck = AppUpdateCheck();
  await updateCheck.checkForUpdate(context);
}

Future<void> basicStatusCheck(BuildContext context) async {
  // Use the new app update service
  AppUpdateCheck updateCheck = AppUpdateCheck();
  await updateCheck.checkForUpdate(context);
}
