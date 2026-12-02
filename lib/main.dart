import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lupus_app/core/services/local_notification_service.dart';
import 'package:lupus_app/core/services/local_storage_service.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';
import 'package:lupus_app/lupus_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await LocalStorageService.instance.init();
  await MedicationViewModel.instance.loadFromStorage();
  await LocalNotificationService.instance.init();
  runApp(const LupusApp());
}
